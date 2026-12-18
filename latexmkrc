#!/usr/bin/env perl
# latexmkrc for local XeLaTeX compilation
# 在 XeLaTeX 生成辅助文件后自动调用 Python 3 脚本生成三列表格形式的图清单与表清单

$pdf_mode = 5;           # 5 = xelatex 模式
$pdflatex = 'xelatex -synctex=1 -interaction=nonstopmode';
$latex = 'xelatex -synctex=1 -interaction=nonstopmode';
$xelatex = 'xelatex -synctex=1 -interaction=nonstopmode';
$bibtex = 'bibtex';       # 使用 bibtex 处理参考文献

# 跨平台检测 Python 3 可执行文件（macOS/Linux 优先 python3，Windows 兼容 python）
sub find_python {
    my $devnull = ($^O eq 'MSWin32') ? 'NUL' : '/dev/null';
    for my $cmd ('python3', 'python') {
        my $rc = system("$cmd -c \"import sys; sys.exit(0 if sys.version_info >= (3, 6) else 1)\" >$devnull 2>&1");
        return $cmd if $rc == 0;
    }
    return 'python3';
}
my $PYTHON = find_python();

# XeLaTeX 完成并由 latexmk 分析辅助文件后，再更新自定义清单。
# 不能在编译前读取：失败的 XeLaTeX 可能已经清空辅助文件。
sub file_contents {
    my ($path) = @_;
    return '' unless -e $path;
    open my $fh, '<:raw', $path or return '';
    local $/;
    return <$fh>;
}

sub update_custom_tables {
    my $before = join("\0", map { file_contents($_) }
        qw(custom_lof.tex custom_lot.tex));
    my $status = system($PYTHON, "make_tables.py");
    return 1 if $status != 0;

    my $after = join("\0", map { file_contents($_) }
        qw(custom_lof.tex custom_lot.tex));
    if ($before ne $after) {
        our $Pout_of_date;
        $Pout_of_date = 'custom figure/table lists updated';
    }
    return 0;
}
add_hook('after_xlatex_analysis', \&update_custom_tables);

# clean 后首次编译时，先提供可被 \input 的占位文件；真正内容由上面的
# after_xlatex_analysis 钩子在本轮辅助文件生成后写入。
if (!-e 'custom_lof.tex' || !-e 'custom_lot.tex') {
    system($PYTHON, "make_tables.py");
}
