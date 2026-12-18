#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
split_color_bw.py
=================

将 Thesis.pdf 按"纸"拆分为两个互补的子 PDF, 用于双面 (twoside) 打印:
    - Thesis_color.pdf : 所有"含图"的纸张(整张纸 = recto+verso) -> 彩色打印
    - Thesis_bw.pdf    : 所有"无图"的纸张(整张纸 = recto+verso) -> 黑白打印

twoside 模式核心规则:
    * 每张纸 = 2 个 PDF 页: 奇数页(recto, 纸张正面) + 偶数页(verso, 纸张反面)
    * LaTeX 在 twoside 下会自动插入 verso 空白页让下一章从奇数页开始
    * 同一张纸的正反面**必须用同一台打印机**(否则无法装订成册)
    * 因此分类必须在 paper-pair 粒度决策, 不可拆开一对

判定规则(per page):
    1. 页面含位图 XObject (Images > 0)             -> 含图
    2. 页面矢量绘制有填充 (fill_count > 0)         -> 含图 (典型 TikZ/pgfplots)
    3. 页面完全空白 (无文本/图像/矢量)             -> verso 补页, 跟随配对纸张
    4. 其他                                        -> 纯文本/表格, 不含图

Paper 决策:
    * 只要 paper 的两张 PDF 页中任一"含图", 整张纸都归入彩色副本
    * 两张都不含图, 则整张纸归入黑白副本 (含 verso 补页)

依赖: pymupdf, pikepdf (conda base 已自带)

用法:
    python3 Tools/split_color_bw.py                    # 默认拆分 ./Thesis.pdf
    python3 Tools/split_color_bw.py --pdf Thesis.pdf
    python3 Tools/split_color_bw.py --out-prefix out   # 自定义输出前缀
    python3 Tools/split_color_bw.py --no-prompt        # 跳过运行时交互询问

交互行为:
    默认情况下, 自动扫描结束后, 脚本会询问是否手动指定彩色页码 (REPLACE 语义):
      - 输入页码 (如 "1, 3, 5-10, 12") -> 仅指定页所在的整张纸 (含其配对 verso)
                                          归入彩色副本; 其余所有纸张全部归入
                                          黑白副本. 自动扫描结果被完全覆盖.
      - 直接回车                         -> 跳过, 使用自动扫描结果 (无变更)
    --no-prompt 可禁用此交互 (用于脚本/CI 场景).
"""

from __future__ import annotations

import argparse
import sys
from dataclasses import dataclass, field
from pathlib import Path

import pymupdf as fitz          # PyMuPDF, 用于页面内容扫描
import pikepdf                  # 用于页面抽取和 PageLabel 设置


# ---------------------------------------------------------------------------
# 扫描结果
# ---------------------------------------------------------------------------
@dataclass
class PageInfo:
    """记录单页的扫描结果。"""
    page_no: int            # 1-based 原页码
    n_images: int           # 位图 XObject 数量
    n_fill: int             # 含 fill 颜色的矢量操作数
    n_stroke: int           # 含 stroke 的矢量操作数
    n_paths: int            # 所有矢量 path 总数
    has_text: bool          # 是否有可见文本
    is_blank: bool          # 是否完全空白(无文本无图像无矢量)
    base_reason: str = ""   # 单页自身分类理由
    # 配对后由 classify_pairs 填充
    pair_kind: str = ""     # "color" | "bw"
    pair_reason: str = ""   # 包含该页的纸张为何归入该类
    sheet_no: int = 0       # 该 PDF 页所在的物理纸张序号 (1-based)

    @property
    def is_color_self(self) -> bool:
        """单页自身是否含图。"""
        return self.base_reason.startswith("color:")


@dataclass
class PaperPair:
    """一张纸 = recto + verso。"""
    sheet_no: int                       # 1-based 物理纸张序号
    recto: PageInfo                     # 奇数页 (必有)
    verso: PageInfo | None              # 偶数页 (最后一页若为奇数则 None)
    kind: str = ""                      # "color" | "bw", 由 classify_pairs 填充

    @property
    def is_color(self) -> bool:
        return self.kind == "color"

    @property
    def pdf_pages(self) -> list[PageInfo]:
        """返回该纸张包含的 PDF 页列表 (按物理顺序 recto->verso)。"""
        return [p for p in (self.recto, self.verso) if p is not None]


# ---------------------------------------------------------------------------
# 单页扫描
# ---------------------------------------------------------------------------
def scan_pages(pdf_path: Path) -> list[PageInfo]:
    """用 PyMuPDF 逐页扫描内容并给出单页分类。"""
    doc = fitz.open(str(pdf_path))
    pages: list[PageInfo] = []

    for i, page in enumerate(doc):
        page_no = i + 1
        images = page.get_images(full=True)
        drawings = page.get_drawings()
        text = page.get_text("text").strip()
        has_text = bool(text)

        n_fill = sum(1 for d in drawings if d.get("fill"))
        n_stroke = sum(1 for d in drawings if d.get("stroke"))
        n_paths = len(drawings)

        info = PageInfo(
            page_no=page_no,
            n_images=len(images),
            n_fill=n_fill,
            n_stroke=n_stroke,
            n_paths=n_paths,
            has_text=has_text,
            is_blank=(not has_text and not images and not drawings),
        )

        # 单页自身分类 (用于 pair 决策, 非最终决策)
        if len(images) > 0:
            info.base_reason = f"color: {len(images)} image(s)"
        elif n_fill > 0:
            info.base_reason = f"color: {n_fill} filled vector op(s)"
        elif info.is_blank:
            info.base_reason = "blank (verso filler)"
        else:
            info.base_reason = "bw"

        pages.append(info)

    doc.close()
    return pages


# ---------------------------------------------------------------------------
# Paper 配对与决策
# ---------------------------------------------------------------------------
def group_into_pairs(pages: list[PageInfo]) -> list[PaperPair]:
    """把所有页面组成 paper pairs.

    twoside 模式下 LaTeX 保证: 第 i 张纸 = pages[2i] + pages[2i+1]
    (除非最后一页是奇数页, 此时 verso 为 None)
    """
    pairs: list[PaperPair] = []
    for i in range(0, len(pages), 2):
        sheet_no = i // 2 + 1
        recto = pages[i]
        verso = pages[i + 1] if i + 1 < len(pages) else None
        pair = PaperPair(sheet_no=sheet_no, recto=recto, verso=verso)
        recto.sheet_no = sheet_no
        if verso:
            verso.sheet_no = sheet_no
        pairs.append(pair)
    return pairs


def classify_pairs(pairs: list[PaperPair]) -> None:
    """根据 pair 中任一页是否含图, 决定整张纸张的类型。

    规则:
      - 任一 PDF 页含图  -> 整张 color
      - 两页都不含图    -> 整张 bw  (含 verso 空白补页也归入 bw)
    """
    for pair in pairs:
        pages_in_pair = [p for p in (pair.recto, pair.verso) if p is not None]
        any_color = any(p.is_color_self for p in pages_in_pair)
        pair.kind = "color" if any_color else "bw"

        for p in pages_in_pair:
            p.pair_kind = pair.kind
            if p.is_color_self:
                p.pair_reason = f"原图页 ({p.base_reason})"
            elif p.is_blank and pair.is_color:
                p.pair_reason = "verso 空白补页, 随含图纸张归入 color"
            elif pair.is_color:
                p.pair_reason = "与含图页同张纸, 必须同副本"
            else:
                p.pair_reason = p.base_reason


# ---------------------------------------------------------------------------
# PDF 抽取
# ---------------------------------------------------------------------------
def extract_pages(
    src_pdf: Path,
    dst_pdf: Path,
    page_numbers: list[int],
    start_label: int | None = None,
) -> None:
    """
    从 src_pdf 抽取指定页码 (1-based) 到 dst_pdf。
    保留:
      - 所有 PDF 对象 (链接、批注、表单) -> pikepdf 经 QPDF 处理无损
      - 页眉/页脚中的逻辑页码 (LaTeX 渲染的 \thepage) -> 属于页面内容流, 自动保留
      - PageLabel St 值 -> 让 PDF 阅读器从指定起始数开始连续编号

    不会保留 (因为 PDF 物理结构所限):
      - 不连续的原始页码: 抽取后的 PDF 在阅读器中显示为 1, 2, 3, ... (从 St 开始)
        但页面上 LaTeX 渲染的页码是原页码, 印刷店按页眉页码排序即可
    """
    src = pikepdf.open(str(src_pdf))
    dst = pikepdf.Pdf.new()

    for pno in page_numbers:
        dst.pages.append(src.pages[pno - 1])  # 0-based

    if start_label is not None and page_numbers:
        page_label_dict = pikepdf.Dictionary(
            Type=pikepdf.Name.PageLabel,
            S=pikepdf.Name.D,            # 阿拉伯数字
            St=start_label,              # 起始页号 = 抽取后第一个 PDF 页的原页码
        )
        root = dst.Root
        root.PageLabels = pikepdf.Dictionary(
            Nums=pikepdf.Array([0, page_label_dict])
        )

    dst.save(str(dst_pdf))
    dst.close()
    src.close()


# ---------------------------------------------------------------------------
# 手动指定彩色页码 (交互模式)
# ---------------------------------------------------------------------------
def parse_page_spec(text: str, max_page: int) -> list[int]:
    """解析 '1, 3, 5-10, 12' 形式的页码字符串, 返回 1-based 去重排序后的页码列表.

    支持:
      - 单页:    5
      - 区间:    10-15
      - 混合:    1, 3, 5-10, 12
      - 空白:    自动忽略

    越界的页码将被跳过并打印 warning.
    """
    text = text.strip()
    if not text:
        return []
    result: set[int] = set()
    for chunk in text.split(','):
        chunk = chunk.strip()
        if not chunk:
            continue
        if '-' in chunk:
            lo_hi = chunk.split('-', 1)
            try:
                a, b = int(lo_hi[0].strip()), int(lo_hi[1].strip())
            except ValueError:
                raise ValueError(f"无法解析页码区间: {chunk!r}")
            if a > b:
                a, b = b, a
            for n in range(a, b + 1):
                if 1 <= n <= max_page:
                    result.add(n)
                else:
                    print(f"[WARN] 跳过超出范围的页码: {n}")
        else:
            try:
                n = int(chunk)
            except ValueError:
                raise ValueError(f"无法解析页码: {chunk!r}")
            if 1 <= n <= max_page:
                result.add(n)
            else:
                print(f"[WARN] 跳过超出范围的页码: {n}")
    return sorted(result)


def ask_manual_color_pages(total: int) -> list[int]:
    """交互式询问用户: 直接指定需要彩色打印的 PDF 页码 (1-based).

    返回用户输入的页码列表 (去重排序); 若用户直接回车, 返回空列表.
    若输入无法解析, 重复询问直至得到合法输入或空输入.

    REPLACE 语义: 用户输入即真理. 一旦指定, 自动扫描结果被完全覆盖:
        - 指定页所在纸张 -> 彩色副本
        - 其余所有纸张    -> 黑白副本
    """
    print()
    print("-" * 70)
    print("[可选] 手动指定彩色打印的 PDF 页码 (将完全覆盖自动扫描)")
    print("-" * 70)
    print(f"  • 当前 PDF 共 {total} 页 (1-based PDF 页码, 不是正文页码)")
    print("  • 支持格式: 单页 5 | 区间 10-15 | 混合 1, 3, 5-10, 12")
    print("  • 指定页所在的整张纸 (含其配对 verso) -> 彩色副本")
    print("  • 未指定的页                        -> 全部归入黑白副本")
    print("  • 自动扫描结果将被完全覆盖, 不会保留")
    print("  • 直接回车 -> 跳过本功能, 使用自动扫描结果")
    print()
    while True:
        try:
            raw = input("请输入页码 (直接回车跳过): ").strip()
        except EOFError:
            print()
            return []
        if not raw:
            return []
        try:
            pages = parse_page_spec(raw, total)
        except ValueError as exc:
            print(f"  [ERROR] {exc}; 请重新输入或直接回车跳过")
            continue
        if not pages:
            print("  [WARN] 没有有效页码, 请重新输入或直接回车跳过")
            continue
        print(f"  [OK] 已接受 {len(pages)} 个 PDF 页码 -> "
              f"{pages[0]}..{pages[-1]} (共 {len(pages)} 页)")
        return pages


def force_pages_to_color(
    pairs: list[PaperPair],
    pdf_page_nos: list[int],
) -> tuple[set[int], list[PaperPair]]:
    """将包含指定 PDF 页的所有 paper pair 强制归入 color, 并更新页面理由.

    同一张纸的正反面 (recto + verso) 必须同副本 (twoside 约束),
    因此只要纸张中任一面被指定为彩色, 整张纸都归入彩色副本.

    返回 (被强制改色的 sheet 序号集合, 被强制改色的 pair 列表).
    """
    wanted = set(pdf_page_nos)
    target_sheets: set[int] = set()
    for pair in pairs:
        for p in pair.pdf_pages:
            if p.page_no in wanted:
                target_sheets.add(pair.sheet_no)
                break

    forced_pairs: list[PaperPair] = []
    for pair in pairs:
        if pair.sheet_no not in target_sheets:
            continue
        forced_pairs.append(pair)
        pair.kind = "color"
        for p in pair.pdf_pages:
            p.pair_kind = "color"
            if p.is_color_self:
                # 原已含图, 保留原理由
                p.pair_reason = f"原图页 ({p.base_reason})"
            elif p.is_blank:
                p.pair_reason = "手动指定为彩色 (含 verso 空白补页)"
            else:
                p.pair_reason = "手动指定为彩色 (原自动扫描判定为黑白)"

    return target_sheets, forced_pairs


# ---------------------------------------------------------------------------
# 装配说明
# ---------------------------------------------------------------------------
def write_assembly_report(
    out_path: Path,
    total_pages: int,
    pairs: list[PaperPair],
    color_pdf: Path,
    bw_pdf: Path,
    manual_pages: list[int] | None = None,
) -> None:
    """生成装配说明 TXT, 按 paper pair 维度展示。

    manual_pages: 用户在运行时手动指定的 PDF 页码列表 (1-based),
        仅用于在报告头部展示; 实际分类已作用于 pairs.
    """
    color_pairs = [p for p in pairs if p.is_color]
    bw_pairs = [p for p in pairs if not p.is_color]
    color_page_nos = [pn for p in color_pairs for pn in
                      ([p.page_no for p in p.pdf_pages])]
    bw_page_nos = [pn for p in bw_pairs for pn in
                   ([p.page_no for p in p.pdf_pages])]

    def collapse(nums: list[int]) -> str:
        """把连续页码合并为区间。"""
        if not nums:
            return "(none)"
        nums = sorted(nums)
        ranges: list[str] = []
        s = prev = nums[0]
        for n in nums[1:]:
            if n == prev + 1:
                prev = n
            else:
                ranges.append(f"{s}-{prev}" if s != prev else f"{s}")
                s = prev = n
        ranges.append(f"{s}-{prev}" if s != prev else f"{s}")
        return ", ".join(ranges)

    def paper_ranges(pl: list[PaperPair]) -> str:
        """纸张列表 -> "Sheet 1: p1-2, Sheet 21: p41-42, ..." 形式。"""
        if not pl:
            return "(none)"
        bits = []
        for p in pl:
            nos = [pp.page_no for pp in p.pdf_pages]
            if len(nos) == 2:
                bits.append(f"Sheet {p.sheet_no}: p{nos[0]},{nos[1]}")
            else:
                bits.append(f"Sheet {p.sheet_no}: p{nos[0]} (lone recto)")
        return "; ".join(bits)

    total_sheets = len(pairs)
    color_sheets = len(color_pairs)
    bw_sheets = len(bw_pairs)

    lines = [
        "=" * 78,
        "Thesis.pdf  分色打印装配说明 (split_color_bw.py)",
        "=" * 78,
        "",
        f"原始 PDF 总页数:           {total_pages} 页  ({total_sheets} 张纸, twoside 双面)",
        f"彩色打印:                  {color_sheets} 张纸  ({len(color_page_nos)} 个 PDF 页)",
        f"黑白打印:                  {bw_sheets} 张纸  ({len(bw_page_nos)} 个 PDF 页)",
        f"彩色节省比例(按纸张):      {(1 - color_sheets/total_sheets)*100:.1f}%",
        "",
    ]
    if manual_pages:
        manual_sheets = sorted({
            pair.sheet_no for pair in pairs
            if any(p.page_no in set(manual_pages) for p in pair.pdf_pages)
        })
        lines.extend([
            "-" * 78,
            "  运行时手动指定 (REPLACE 模式)",
            "-" * 78,
            f"  用户手动指定的 PDF 页码 ({len(manual_pages)} 个):",
            f"  {collapse(manual_pages)}",
            f"  影响 {len(manual_sheets)} 张物理纸张 -> 整张归入彩色副本",
            f"  其余 {total_sheets - len(manual_sheets)} 张纸全部归入黑白副本",
            f"  (自动扫描结果被完全覆盖, 不会保留)",
            "",
        ])
    lines.extend([
        "-" * 78,
        "  生成文件",
        "-" * 78,
        f"  彩色副本: {color_pdf.name}  ({color_sheets} 张纸 / {len(color_page_nos)} PDF 页)",
        f"  黑白副本: {bw_pdf.name}     ({bw_sheets} 张纸 / {len(bw_page_nos)} PDF 页)",
        "",
        "-" * 78,
        "  重要: twoside 双面打印约束",
        "-" * 78,
        "  同一张纸的正反面 (recto + verso) 必须用同一台打印机打印,",
        "  否则无法装订. 因此本脚本按 paper pair 粒度决策,",
        "  绝不会把同一张纸的两面拆到不同副本.",
        "",
        "-" * 78,
        "  彩色副本包含的纸张 (按物理顺序)",
        "-" * 78,
        f"  共 {color_sheets} 张纸:",
        f"  {paper_ranges(color_pairs)}",
        "",
        "-" * 78,
        "  黑白副本包含的纸张 (按物理顺序)",
        "-" * 78,
        f"  共 {bw_sheets} 张纸:",
        f"  {paper_ranges(bw_pairs)}",
        "",
        "-" * 78,
        "  装订流程 (推荐步骤)",
        "-" * 78,
        "  1. 在 Adobe Acrobat / Foxit 中确认两个副本均为双面打印 (twoside)",
        "  2. 彩色副本送彩色打印机, 黑白副本送黑白打印机",
        "  3. 出纸后, 按原始页码升序逐张插入正确副本的纸张",
        "     即按 1, 2, 3, 4, ..., 148 的页码顺序, 每张纸看页眉页码选择副本",
        "  4. 装订成册后与原 Thesis.pdf 完全一致",
        "",
        "-" * 78,
        "  Adobe Acrobat 合并小技巧 (可选)",
        "-" * 78,
        "  - 工具 > 合并文件 > 将两个 PDF 按页码排序后合并为一份",
        "  - 勾选'保留页面标签'可让合并 PDF 显示原始页码",
        "  - 合并后这份 PDF 也是双面的, 可作为电子归档版本",
        "",
        "-" * 78,
        "  详细每纸分类",
        "-" * 78,
        f"{'Sheet':>5}  {'Recto':>5}  {'Verso':>5}  {'类型':<6}  {'详情'}",
        "-" * 78,
    ])

    for pair in pairs:
        recto_no = pair.recto.page_no
        verso_no = pair.verso.page_no if pair.verso else "(无)"
        kind_str = "COLOR" if pair.is_color else "  BW  "
        # 详情
        if pair.is_color:
            if pair.recto.is_color_self and pair.verso and pair.verso.is_color_self:
                detail = "两面均含图"
            elif pair.recto.is_color_self and pair.verso and not pair.verso.is_color_self:
                if pair.verso.is_blank:
                    detail = f"recto {pair.recto.base_reason}; verso 空白补页"
                else:
                    detail = f"recto {pair.recto.base_reason}; verso: {pair.verso.pair_reason}"
            elif pair.verso and pair.verso.is_color_self and not pair.recto.is_color_self:
                if pair.recto.is_blank:
                    detail = f"recto 空白补页; verso {pair.verso.base_reason}"
                else:
                    detail = f"recto: {pair.recto.pair_reason}; verso {pair.verso.base_reason}"
            else:
                # 无任一面自动含图 -> 通常是手动指定, pair_reason 已被覆盖
                reasons = [p.pair_reason for p in pair.pdf_pages if p.pair_reason]
                if reasons:
                    detail = "; ".join(reasons)
                else:
                    detail = "color"
        else:
            if pair.recto.is_blank or (pair.verso and pair.verso.is_blank):
                detail = "至少一面是 verso 空白补页"
            else:
                detail = "纯文本/表格, 无图"
        lines.append(
            f"{pair.sheet_no:>5}  {recto_no:>5}  {verso_no:>5}  {kind_str:<6}  {detail}"
        )

    lines.append("=" * 78)
    out_path.write_text("\n".join(lines) + "\n", encoding="utf-8")


# ---------------------------------------------------------------------------
# 主流程
# ---------------------------------------------------------------------------
def main() -> int:
    parser = argparse.ArgumentParser(
        description='将 Thesis.pdf 按 paper pair (twoside 纸张) 拆分为彩色/黑白两份副本。',
    )
    parser.add_argument(
        "--pdf", default="Thesis.pdf",
        help="输入 PDF 路径 (默认: Thesis.pdf)",
    )
    parser.add_argument(
        "--out-prefix", default=None,
        help="输出文件前缀 (默认: Thesis.pdf -> Thesis_color.pdf / Thesis_bw.pdf)",
    )
    parser.add_argument(
        "--quiet", action="store_true",
        help="只输出最终统计, 不打印每张纸明细",
    )
    parser.add_argument(
        "--no-prompt", action="store_true",
        help="跳过运行时手动指定页码的交互提示 (用于脚本/批处理场景)",
    )
    args = parser.parse_args()

    pdf_path = Path(args.pdf).resolve()
    if not pdf_path.exists():
        print(f"[ERROR] 找不到 PDF: {pdf_path}", file=sys.stderr)
        return 1

    # 输出前缀
    if args.out_prefix:
        prefix = Path(args.out_prefix)
    else:
        prefix = pdf_path.with_suffix("")

    color_out = prefix.parent / "output" / f"{prefix.name}_color.pdf"
    bw_out = prefix.parent / "output" / f"{prefix.name}_bw.pdf"
    report_out = prefix.parent / "output" / f"{prefix.name}_assembly.txt"
    color_out.parent.mkdir(parents=True, exist_ok=True)

    print(f"[1/4] 扫描页面内容: {pdf_path.name}")
    pages = scan_pages(pdf_path)
    total = len(pages)

    # 关键: 按 paper pair 配对并决策
    pairs = group_into_pairs(pairs_init=pages) if False else group_into_pairs(pages)
    classify_pairs(pairs)

    # ------------------------------------------------------------------
    # [可选] 运行时询问用户是否手动指定彩色页码
    # ------------------------------------------------------------------
    manual_pages: list[int] = []
    if not args.no_prompt:
        manual_pages = ask_manual_color_pages(total)

    if manual_pages:
        # REPLACE 语义: 先把自动扫描结果完全清零 (所有 pair -> bw),
        # 然后只把指定页所在的纸张强制归入 color.
        # 否则自动扫描的彩色纸张会"残留"在彩色副本里.
        for pair in pairs:
            pair.kind = "bw"
            for p in pair.pdf_pages:
                p.pair_kind = "bw"
                p.pair_reason = p.base_reason  # 重置为最朴素的理由

        forced_sheets, forced_pairs = force_pages_to_color(pairs, manual_pages)
        if forced_pairs:
            print(
                f"[INFO] REPLACE 模式 -> 用户指定 {len(manual_pages)} 个 PDF 页码,"
                f" 仅这 {len(forced_sheets)} 张纸归入彩色副本,"
                f" 其余 {len(pairs) - len(forced_sheets)} 张纸全部归入黑白副本"
            )
        else:
            print(
                f"[WARN] 手动指定的页码 ({manual_pages}) 没有命中任何纸张,"
                f" 请确认页码范围"
            )
            manual_pages = []  # 没有任何作用, 不传递给 report

    color_pairs = [p for p in pairs if p.is_color]
    bw_pairs = [p for p in pairs if not p.is_color]

    # 抽取的页码列表 (按 paper 顺序, 每纸 1-2 页)
    color_page_nos = [pp.page_no for p in color_pairs for pp in p.pdf_pages]
    bw_page_nos = [pp.page_no for p in bw_pairs for pp in p.pdf_pages]

    if not args.quiet:
        print(f"\n      总 PDF 页数:  {total}  ({len(pairs)} 张纸)")
        print(f"      彩色纸张:     {len(color_pairs)} ({len(color_page_nos)} PDF 页)")
        print(f"      黑白纸张:     {len(bw_pairs)} ({len(bw_page_nos)} PDF 页)")

    print(f"\n[2/4] 抽取彩色副本: {color_out.name}")
    color_st = color_page_nos[0] if color_page_nos else 1
    extract_pages(pdf_path, color_out, color_page_nos, start_label=color_st)

    print(f"[3/4] 抽取黑白副本: {bw_out.name}")
    bw_st = bw_page_nos[0] if bw_page_nos else 1
    extract_pages(pdf_path, bw_out, bw_page_nos, start_label=bw_st)

    print(f"[4/4] 生成装配说明: {report_out.name}")
    write_assembly_report(
        report_out, total, pairs,
        color_out, bw_out,
        manual_pages=manual_pages,
    )

    print()
    print("=" * 56)
    saving = (1 - len(color_pairs)/len(pairs)) * 100
    print(f"完成! 彩印节省(按纸张): {saving:.1f}%")
    print(f"  彩色副本: {color_out}  ({len(color_pairs)} 张纸 / {len(color_page_nos)} 页)")
    print(f"  黑白副本: {bw_out}  ({len(bw_pairs)} 张纸 / {len(bw_page_nos)} 页)")
    print(f"  装配说明: {report_out}")
    print(f"  PageLabel St: color={color_st}, bw={bw_st}")
    print("=" * 56)
    return 0


if __name__ == "__main__":
    sys.exit(main())
