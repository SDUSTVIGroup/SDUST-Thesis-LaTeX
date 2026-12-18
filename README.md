# SDUST-Thesis-LaTeX

山东科技大学（SDUST）硕士 / 博士学位论文 LaTeX 模板，基于实测通过的博士学位论文排版工程整理，严格遵循山东科技大学研究生学位论文格式规范。

## 项目特性

- **硕博一键自动切换**：只需在 `Tex/Frontinfo.tex` 中修改 `\DEGREE` 与 `\degreetype`，封面 1、封面 2、正文页眉、学位论文数据集及英文目录末尾自动联动更新。
- **完整双语目录与图表清单**：原生支持中文目录（`目录`）、英文目录（`Contents`），并通过 `latexmkrc` + `make_tables.py` 自动生成符合学校规范的三列表格形式双语图清单与表清单。
- **自动变量注释表**：在正文中使用 `\newvar` / `\var` 注册符号后，前置「变量注释表」自动汇总符号说明与首次出现页码。
- **规范参考文献样式**：内置 GB/T 7714-2015 参考文献样式，默认隐藏期刊/会议论文中的 `/OL`、URL 与 DOI（保留 `@online` 电子资源链接），支持一键切回完整显示。
- **开箱即用的示例文档**：仓库内默认正文即《模板使用指南与排版规范示例》，涵盖公式、三线表、跨页长表、多子图、TikZ / PGFPlots 绘图、算法伪代码、代码清单、附录与学位论文数据集；编译后的 `Thesis.pdf` 可直接作为排版参考手册阅读。
- **跨平台本地字体管理**：通过 `Fonts/latex-chinese-fonts` 子模块与仓库内置 `Fonts/extra/STXINWEI.TTF` 统一管理中英文字体，开箱即用，减少 Windows / macOS / Linux 跨系统排版差异。

---

## 环境要求与重要说明

> [!WARNING]
> **不建议使用 Overleaf 编译本模板**
> 1. 本模板需通过 `latexmk` 在 XeLaTeX 编译后自动调用 Python 3 脚本（`make_tables.py`）生成符合学校要求的三列表格形式图清单与表清单，Overleaf 沙箱环境不支持此类自定义 Python 构建钩子；
> 2. 本模板通过 Git Submodule 引入 `latex-chinese-fonts` 字体仓库，在 Overleaf 上同步不便且较易触发免费版编译超时。

### 推荐本地环境

推荐使用：**TeX Live（2023 及以上） + VS Code + LaTeX Workshop 插件 + Python 3（3.6+）**。

1. **TeX Live / MacTeX**：
   - Windows / Linux：建议完整安装 [TeX Live](https://www.tug.org/texlive/)（国内可选清华/中科大镜像源）。Windows 用户需同时安装 Perl（如 [Strawberry Perl](https://strawberryperl.com/)），供 `latexmk` 运行。
   - macOS：建议安装完整版 [MacTeX](https://www.tug.org/mactex/)（已自带 XeLaTeX、BibTeX、Perl 与 `latexmk`）。
2. **VS Code + LaTeX Workshop**：
   - 安装 [Visual Studio Code](https://code.visualstudio.com/)，并在扩展商店搜索安装 **LaTeX Workshop** 插件。本仓库已内置 `.vscode/settings.json`，打开项目根目录即可直接编译。
3. **Python 3**：
   - 需 Python 3.6 及以上版本，并确保 `python3`（macOS / Linux）或 `python`（Windows）已加入系统 `PATH`。
   - `make_tables.py` 仅使用 Python 标准库，**无需安装任何第三方依赖**。

### 关于字体与「华文新魏」说明

模板在 `Thesis.tex` 中设置 `fontset=none`，正文宋体、黑体、楷体、仿宋、隶书以及英文字体（Times New Roman、Courier New）均直接从 `Fonts/latex-chinese-fonts` 子模块加载，无需依赖系统字体或 Fandol 字体。

第二封面校名「山东科技大学」使用华文新魏（`\hwyy`）。由于上游仓库 `Haixing-Hu/latex-chinese-fonts` 未收录华文新魏，本仓库已在 `Fonts/extra/STXINWEI.TTF` 中直接随模板内置该字体，递归克隆后即可零配置正常显示。同时 `Style/sdustthesis.cls` 仍保留三层自动解析策略（`Fonts/extra/STXINWEI.TTF` -> 系统已安装的 `STXinwei` -> 子模块内 `Fonts/latex-chinese-fonts/chinese/隶书/LiSu.ttf` 回退），以保证极端环境下的可编译性。

---

## 获取模板

本模板通过 Git Submodule 引入字体仓库 [`Haixing-Hu/latex-chinese-fonts`](https://github.com/Haixing-Hu/latex-chinese-fonts)，**请务必使用递归克隆**：

```bash
git clone --recursive <repo-url>
cd SDUST-Thesis-LaTeX
```

如果之前已执行过普通的 `git clone`（导致 `Fonts/latex-chinese-fonts` 目录为空），请在仓库根目录运行以下命令补拉子模块：

```bash
git submodule update --init --recursive
```

---

## 编译方法

### 1. 命令行编译（推荐）

在仓库根目录执行：

```bash
# 完整编译（自动执行 XeLaTeX -> BibTeX -> make_tables.py -> XeLaTeX 直至收敛）
latexmk -pdf Thesis.tex

# 清理中间辅助文件与生成的 PDF
latexmk -C
```

> 说明：项目根目录的 `latexmkrc` 已配置 `$pdf_mode = 5`（XeLaTeX 模式）、自动调用 `bibtex`，并在 `after_xlatex_analysis` 钩子中自动调用 Python 3 运行 `make_tables.py` 更新 `custom_lof.tex` 和 `custom_lot.tex`。如仅需清理中间辅助文件而保留 `Thesis.pdf`，可使用 `latexmk -c`。

### 2. VS Code 一键编译

仓库已内置 `.vscode/settings.json`，配置了默认构建配方 **`latexmk (XeLaTeX)`**（对应工具 `latexmk-xelatex`，执行 `latexmk -pdf -synctex=1 -interaction=nonstopmode -file-line-error %DOCFILE%`）：

1. 使用 VS Code 打开本仓库根目录，并打开 `Thesis.tex`。
2. 按快捷键 `Ctrl+Alt+B`（macOS：`Cmd+Option+B`），或点击编辑器右上角的绿色编译按钮执行构建。
3. 编译完成后按 `Ctrl+Alt+V`（macOS：`Cmd+Option+V`）在内置标签页预览 `Thesis.pdf`（支持 SyncTeX 正反向定位）。
4. 为避免每次保存都触发耗时重编译，内置配置默认设置 `"latex-workshop.latex.autoBuild.run": "never"`，按需手动触发编译即可。

---

## 快速上手与配置说明

### 1. 修改论文基本信息

编辑 `Tex/Frontinfo.tex` 中的中英文题目、作者、指导教师、学院、学科专业、学号、答辩日期与委员会成员、关键词、资助项目（`\coverfunding`）及总页数（`\totalpages`）等字段，编译后会自动同步到封面 1、封面 2 与文末「学位论文数据集」。

正文各章节由 `Tex/Mainmatter.tex` 统一引入，摘要在 `Tex/Frontmatter.tex`，变量注释表在 `Tex/Prematter.tex`，简历、致谢与学位论文数据集在 `Tex/Backmatter.tex`，参考文献条目维护在 `Biblio/ref.bib`。

### 2. 博士与硕士模式切换

只需在 `Tex/Frontinfo.tex` 中修改核心开关 `\DEGREE{...}` 与学位类别 `\degreetype{...}`：

```tex
% 博士学位论文（默认）
\DEGREE{Doctor}
\degreetype{工学} % 可按实际修改为 理学、管理学 等

% 硕士学位论文
\DEGREE{Master}
\degreetype{工学} % 学术硕士填 工学/理学 等；专业硕士填 工程 等
```

切换后，以下位置全部自动联动，无需手动改动其他样式文件：

| 联动位置 | `\DEGREE{Doctor}`（博士） | `\DEGREE{Master}`（硕士） |
| :--- | :--- | :--- |
| 封面 1 学位标题 | `博士学位论文` | `工学硕士学位论文` / `工程硕士学位论文`（由 `\degreetype` 拼接） |
| 封面 2 学位标题 | `博士学位论文` | `硕士学位论文` |
| 正文页眉 | `山东科技大学博士学位论文` | `山东科技大学硕士学位论文` |
| 英文目录末尾条目 | `Dissertation Data Collection` | `Thesis Data Collection` |
| 学位论文数据集 | 学位级别自动同步为 `博士` | 学位级别自动同步为 `硕士` |

### 3. 参考文献样式切换

模板在 `Thesis.tex` 中默认启用了定制样式 `Biblio/gbt7714-numerical-nolink`：

```tex
% Thesis.tex
\renewcommand{\artxbibtexnum}{Biblio/gbt7714-numerical-nolink}
```

- **默认状态（`gbt7714-numerical-nolink`）**：遵循 GB/T 7714-2015 顺序编码制，隐藏期刊文章与会议论文中的 `/OL`、URL 与 DOI，同时保留 `@online` 电子资源的 `[EB/OL]` 标识与链接。
- **切回完整链接样式**：直接注释 `Thesis.tex` 中的上述 `\renewcommand{\artxbibtexnum}{...}` 一行，即可回退至 `Biblio/gbt7714-numerical`，显示全部 `/OL`、URL 与 DOI。

### 4. 附录开启 / 关闭

模板默认开启附录示例（`Tex/Appendix.tex`）。如果论文不含附录，请同步注释以下两处代码后重新编译：

1. `Thesis.tex` 末尾的附录引入代码：
   ```tex
   % \cleardoublepage%
   % \appendix% initialize the environment
   % \input{Tex/Appendix}% appendix content
   ```
2. `Style/sdustthesis.cls` 中 `\addtoctailentries` 与 `\addengtoctailentries` 的附录目录项：
   ```tex
   % \noindent 附录\par
   % \noindent Appendix\par
   ```

---

## 项目目录结构

```text
SDUST-Thesis-LaTeX/
├── Thesis.tex                     # 主入口文档（文档类选项、样式与各部分汇总）
├── latexmkrc                      # latexmk 配置（XeLaTeX 模式 + 自动图表清单钩子）
├── make_tables.py                 # 解析 .lof/.lot 生成三列表格形式双语图表清单
├── LICENSE                        # GNU GPL v3.0 开源协议
├── README.md                      # 项目说明文档
├── .gitmodules                    # Git 子模块配置（指向 latex-chinese-fonts）
├── .vscode/
│   └── settings.json              # VS Code LaTeX Workshop 编译配方配置
├── Style/
│   ├── sdustthesis.cls            # 山东科技大学学位论文文档类核心定义
│   ├── sdustthesis.cfg            # 模板标签与字段名称配置
│   ├── artratex.sty               # 宏包加载、页眉页脚、图表与参考文献设置
│   ├── artratex-config.sty        # artratex 扩展配置
│   └── artracom.sty               # 常用自定义命令（如矢量/矩阵/单位宏）
├── Tex/
│   ├── Frontinfo.tex              # 论文元数据与硕博切换开关（用户主要修改处）
│   ├── Cover.tex                  # 封面 1 排版定义
│   ├── Frontmatter.tex            # 封面 2、声明页与中英文摘要
│   ├── Prematter.tex              # 变量注释表
│   ├── Mainmatter.tex             # 正文章节引入入口
│   ├── Chap1_Intro.tex            # 示例第 1 章：模板简介与环境配置
│   ├── Chap2_Elements.tex         # 示例第 2 章：常用排版元素示例
│   ├── Chap3_Format_FAQ.tex       # 示例第 3 章：排版规范与常见问题
│   ├── Appendix.tex               # 附录示例
│   └── Backmatter.tex             # 作者简历、致谢与学位论文数据集
├── Biblio/
│   ├── ref.bib                    # 示例 BibTeX 参考文献数据库
│   ├── gbt7714-numerical-nolink.bst  # 默认样式（隐藏期刊/会议 /OL、URL、DOI）
│   ├── gbt7714-numerical.bst      # GB/T 7714-2015 顺序编码制原始样式
│   ├── gbt7714-author-year.bst    # GB/T 7714-2015 著者-出版年制样式
│   └── gb7714-2015*.{bbx,cbx}     # biblatex 配套样式文件
├── Img/
│   ├── sdust-logo.pdf             # 山东科技大学校徽矢量图
│   └── demo_*.{pdf,png}           # 示例插图（单图、多子图与位图）
├── Fonts/
│   ├── extra/
│   │   └── STXINWEI.TTF           # 仓库内置华文新魏字体（供内封面校名使用）
│   └── latex-chinese-fonts/       # Git 子模块：跨平台中英文字体库
└── Tools/
    └── split_color_bw.py          # 双面打印按纸张拆分彩印与黑白 PDF 实用工具
```

---

## 附赠实用工具：双面打印分色拆分脚本

论文终稿送印时，全本彩印成本较高。仓库在 `Tools/split_color_bw.py` 附赠了一个按**物理纸张（正反两面配对）**自动拆分彩印与黑白 PDF 的脚本：只要一张纸的正反面中任意一面含位图或彩色填充矢量图，整张纸归入彩印副本，其余纸张归入黑白副本，既保证双面装订不错页，又能显著节省打印费用。

### 安装依赖

主模板编译不需要以下依赖，仅在使用该打印工具时安装：

```bash
pip install pymupdf pikepdf
```

### 使用方法

在仓库根目录执行（输出文件自动保存在 `output/` 目录下）：

```bash
# 默认扫描当前目录的 Thesis.pdf（扫描后会交互询问是否手动覆盖彩色页码，直接回车采用自动结果）
python3 Tools/split_color_bw.py

# 指定输入 PDF 与输出前缀
python3 Tools/split_color_bw.py --pdf Thesis.pdf --out-prefix my_thesis

# 跳过交互询问，直接使用自动扫描结果（适合批处理）
python3 Tools/split_color_bw.py --no-prompt

# 精简终端输出（仅显示统计摘要）
python3 Tools/split_color_bw.py --quiet
```

运行后将在 `output/` 目录生成三个文件：

- `output/Thesis_color.pdf`：彩色双面打印副本（所有含图纸张）
- `output/Thesis_bw.pdf`：黑白双面打印副本（纯文本/表格纸张）
- `output/Thesis_assembly.txt`：逐张纸分类明细、彩印节省比例与插页装订指引

---

## 版本记录（Changelog）

### v1.0.0

首个开源正式版本，基于实测通过的山东科技大学博士学位论文排版工程整理发布：

- 完整保留山东科技大学学位论文页面边距、字体字号、固定行距（20pt）、页眉页脚、中英文目录、变量注释表及 33 项学位论文数据集格式规范。
- 支持博士 / 硕士模式一键自动切换（`\DEGREE{Doctor|Master}` 与 `\degreetype{工学|工程}` 自动联动封面 1、封面 2、正文页眉、数据集与英文目录末尾条目）。
- 采用 `Haixing-Hu/latex-chinese-fonts` Git 子模块管理跨平台字体，并直接内置 `Fonts/extra/STXINWEI.TTF`（华文新魏）用于内封面校名排版。
- 内置 `latexmkrc` + `make_tables.py` 自动生成符合学校规范的三列表格形式双语图清单与表清单，并附带 VS Code LaTeX Workshop 配置文件与 `Tools/split_color_bw.py` 双面打印分色拆分工具。
- 提供完整的《模板使用指南与排版规范示例》正文、原创示例插图、15 篇多类型示例 BibTeX 文献（默认 `gbt7714-numerical-nolink`）与附录模板，遵循 GNU GPL v3.0 协议开源。

---

## 致谢与开源协议

本模板遵循 **[GNU General Public License v3.0 (GPL-3.0)](LICENSE)** 开源协议发布。您可以自由使用、修改和分发本模板，但基于本模板的衍生作品同样需遵循 GPL-3.0 协议并保留版权声明。

衷心感谢以下优秀开源项目的作者与维护者：

- **[ucasthesis](https://github.com/mohuangrui/ucasthesis)**（Huangrui Mo）—— 提供了优雅稳健的中文学位论文 LaTeX 文档类基础框架
- **[gbt7714-bibtex-style](https://github.com/zepinglee/gbt7714-bibtex-style)**（Zeping Lee）—— 提供了高质量的 GB/T 7714-2015 参考文献 BibTeX 样式
- **[latex-chinese-fonts](https://github.com/Haixing-Hu/latex-chinese-fonts)**（Haixing Hu）—— 提供了开箱即用的跨平台中英文字体集合
