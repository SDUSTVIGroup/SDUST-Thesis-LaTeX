#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
为 XeLaTeX + latexmk 环境生成三列表格形式的图清单和表清单
从 .lof/.lot 提取序号、题注和页码
"""

import os


def write_if_changed(filename, content):
    """Only rewrite generated files when their content has changed."""
    try:
        with open(filename, 'r', encoding='utf-8') as f:
            if f.read() == content:
                return
    except FileNotFoundError:
        pass

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)


def _skip_whitespace(text, position):
    while position < len(text) and text[position].isspace():
        position += 1
    return position


def _parse_group(text, position, opening='{', closing='}'):
    """Return one balanced TeX group and the position after it."""
    position = _skip_whitespace(text, position)
    if position >= len(text) or text[position] != opening:
        return None, position

    depth = 1
    start = position + 1
    position += 1
    while position < len(text):
        char = text[position]
        if char == '\\':
            # An escaped brace is content, not a group delimiter.
            position += 2
            continue
        if char == opening:
            depth += 1
        elif char == closing:
            depth -= 1
            if depth == 0:
                return text[start:position], position + 1
        position += 1

    return None, position


def _remove_cite_commands(caption):
    """Remove citation commands while preserving all other TeX content."""
    citation_commands = {
        'cite', 'citep', 'citet', 'citeauthor', 'citeyear',
        'parencite', 'textcite', 'autocite'
    }
    result = []
    position = 0
    while position < len(caption):
        if caption[position] != '\\':
            result.append(caption[position])
            position += 1
            continue

        command_end = position + 1
        while (command_end < len(caption)
               and (caption[command_end].isalpha() or caption[command_end] in '@*')):
            command_end += 1
        command = caption[position + 1:command_end].rstrip('*')
        if command not in citation_commands:
            result.append(caption[position])
            position += 1
            continue

        position = _skip_whitespace(caption, command_end)
        # Citation commands may have one or more optional square-bracket arguments.
        while True:
            optional, optional_end = _parse_group(caption, position, '[', ']')
            if optional is None:
                break
            position = _skip_whitespace(caption, optional_end)
        # Remove all citation-key groups, including the usual {key} group.
        while position < len(caption) and caption[position] == '{':
            keys, position = _parse_group(caption, position)
            if keys is None:
                break
            position = _skip_whitespace(caption, position)

    return ''.join(result).strip()


def _remove_line_breaks(caption):
    """Remove forced line breaks so list entries wrap naturally.

    Captions may contain manual breaks (e.g. the \\capbreak command used to
    balance a caption in the body text).  Such breaks only make sense for the
    figure/table itself, not for the generated list of figures/tables, where
    the entry should simply flow and wrap by itself.
    """
    break_commands = {
        'newline', 'linebreak', 'par', 'hfillbreak', 'hfilbreak'
    }
    result = []
    position = 0
    while position < len(caption):
        if caption[position] != '\\':
            result.append(caption[position])
            position += 1
            continue

        # '\\' (a doubled backslash) is a line break as well.
        if position + 1 < len(caption) and caption[position + 1] == '\\':
            next_is_space = (position + 2 < len(caption)
                             and caption[position + 2].isspace())
            prev_is_space = bool(result) and result[-1].isspace()
            if not next_is_space and not prev_is_space:
                result.append(' ')
            position += 2
            continue

        command_end = position + 1
        while (command_end < len(caption)
               and (caption[command_end].isalpha() or caption[command_end] in '@*')):
            command_end += 1
        command = caption[position + 1:command_end].rstrip('*')

        # \texorpdfstring{<text>}{<pdf text>}: keep only the PDF-safe variant.
        if command == 'texorpdfstring':
            position = _skip_whitespace(caption, command_end)
            first, position = _parse_group(caption, position)
            if first is None:
                result.append(caption[position])
                position += 1
                continue
            position = _skip_whitespace(caption, position)
            second, position = _parse_group(caption, position)
            if second is None:
                second = ''
            result.append(second)
            continue

        if command in break_commands:
            # Replace the break by a single space, without creating a double
            # space when the caption already carries one next to the break.
            next_is_space = (command_end < len(caption)
                             and caption[command_end].isspace())
            prev_is_space = bool(result) and result[-1].isspace()
            if not next_is_space and not prev_is_space:
                result.append(' ')
            position = command_end
            continue

        result.append(caption[position])
        position += 1

    # A removed break may leave two spaces behind; keep single spacing.
    while '  ' in ''.join(result):
        result = list(''.join(result).replace('  ', ' '))

    return ''.join(result).strip()


def _parse_numberline(entry):
    marker = r'\numberline'
    marker_position = entry.find(marker)
    if marker_position < 0:
        return None

    position = _skip_whitespace(entry, marker_position + len(marker))
    number, position = _parse_group(entry, position)
    caption, position = _parse_group(entry, position)
    if number is None or caption is None:
        return None

    caption = caption.lstrip()
    if caption.startswith(r'\ignorespaces'):
        caption = caption[len(r'\ignorespaces'):].lstrip()
    caption = _remove_cite_commands(caption)
    return number, _remove_line_breaks(caption)


def _extract_contentsline_entries(content, entry_type):
    """Parse contentsline records without losing nested TeX groups."""
    marker = r'\contentsline'
    position = 0
    results = []
    while True:
        marker_position = content.find(marker, position)
        if marker_position < 0:
            break

        position = marker_position + len(marker)
        line_type, position = _parse_group(content, position)
        entry, position = _parse_group(content, position)
        page, position = _parse_group(content, position)
        if line_type != entry_type or entry is None or page is None:
            continue

        parsed_entry = _parse_numberline(entry)
        if parsed_entry is not None:
            number, caption = parsed_entry
            results.append((number, caption, page.strip()))

    return results


def extract_from_lot_file(filename, entry_type):
    """
    从 .lof 或 .lot 文件中提取序号、题注和页码
    返回列表：[(序号, 题注, 页码), ...]
    """
    if not os.path.exists(filename):
        return []

    with open(filename, 'r', encoding='utf-8') as f:
        content = f.read()

    return _extract_contentsline_entries(content, entry_type)


def generate_latex_table(items, table_type):
    """
    生成 LaTeX 表格代码
    items: [(序号, 题注, 页码), ...] - 每个图表可能有两条记录（中英文）
    table_type: 'figure' 或 'table'
    格式：三列（图【表】序号、图【表】名称、页码），所有框线
    所有单元格内容居中，5号字，不加粗
    """
    if not items:
        return "% 等待下一次编译生成表格...\n"

    prefix = "图" if table_type == 'figure' else "表"
    prefix_en = "Fig." if table_type == 'figure' else "Table"

    latex_out = [
        r"\zihao{5}",  # 5号字
        r"\mdseries",  # 确保字体不加粗
        r"\linespread{1.0}\selectfont",  # 重置行距
        r"\newcolumntype{P}[1]{>{\centering\arraybackslash}p{#1}}",  # 定义居中的 p 列类型
        r"\renewcommand{\arraystretch}{1.3}",  # 固定行距18磅（约1.71倍，5号字约10.5pt）
        r"\begin{longtable}{|P{2cm}|P{11.5cm}|P{1cm}|}",  # 总宽度 15cm，接近文本区域最大宽度
        r"\hline",
        rf"{prefix}序号 & {prefix}名称 & 页码 \\",
        r"\hline",
        r"\endhead",
        r"\hline",
        r"\endfoot"
    ]

    # 按序号分组：中英文配对的题注序号相同
    grouped = {}
    for num, caption, page in items:
        if num not in grouped:
            grouped[num] = []
        grouped[num].append((caption, page))

    # 按序号排序输出
    for num in sorted(grouped.keys(), key=lambda x: [int(p) if p.isdigit() else p for p in x.split('.')]):
        entries = grouped[num]
        if len(entries) == 2:
            # 有中英文两条，取中文在前、英文在后（根据页码相同判断）
            zh_caption, zh_page = entries[0] if entries[0][1] == entries[1][1] else entries[1]
            en_caption, en_page = entries[1] if entries[0][1] == entries[1][1] else entries[0]
            # 中文行
            num_text = prefix + " " + num
            latex_out.append(num_text + " & " + zh_caption + " & " + zh_page + r" \\ \hline")
            # 英文行
            num_text_en = prefix_en + " " + num
            latex_out.append(num_text_en + " & " + en_caption + " & " + zh_page + r" \\ \hline")
        else:
            # 只有一条（中文或英文）
            caption, page = entries[0]
            num_text = prefix + " " + num
            latex_out.append(num_text + " & " + caption + " & " + page + r" \\ \hline")

    latex_out.append(r"\end{longtable}")
    return '\n'.join(latex_out)

def main():
    # 从 .lof/.lot 提取序号、题注和页码；解析器支持题注中的嵌套花括号。
    figures_info = extract_from_lot_file('Thesis.lof', 'figure')
    tables_info = extract_from_lot_file('Thesis.lot', 'table')

    # 生成图清单表格
    lof_latex = generate_latex_table(figures_info, 'figure')
    write_if_changed('custom_lof.tex', lof_latex)

    # 生成表清单表格
    lot_latex = generate_latex_table(tables_info, 'table')
    write_if_changed('custom_lot.tex', lot_latex)

    # 计算实际图表数量（每两条记录算一个图表）
    num_figures = len(figures_info) // 2
    num_tables = len(tables_info) // 2
    print(f"已生成图清单表格 ({num_figures} 个图)")
    print(f"已生成表清单表格 ({num_tables} 个表)")

if __name__ == '__main__':
    main()
