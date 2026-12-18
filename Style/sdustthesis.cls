%---------------------------------------------------------------------------%
%-                                                                         -%
%-                           Document Class                                -%
%-                                                                         -%
%---------------------------------------------------------------------------%
%- Copyright (C) Huangrui Mo <huangrui.mo@gmail.com> 
%- This is free software: you can redistribute it and/or modify it
%- under the terms of the GNU General Public License as published by
%- the Free Software Foundation, either version 3 of the License, or
%- (at your option) any later version.
%---------------------------------------------------------------------------%
%->> Identification
%---------------------------------------------------------------------------%
\NeedsTeXFormat{LaTeX2e}%
\newcommand*\@iflatexlater{\@ifl@t@r\fmtversion}%
\@iflatexlater{2017/01/01}{}{%
    \ClassError{sdustthesis}{TeXLive/MikTex >= 2017 is required ...}{}%
}
\ProvidesClass{sdustthesis}[2026/12/18 v1.0.0 SDUST Thesis LaTeX document class]%
%---------------------------------------------------------------------------%
%->> Declare options
%---------------------------------------------------------------------------%
%-
%-> Layout
%-
\DeclareOption{oneside}{%
    \PassOptionsToClass{oneside}{ctexbook}%
}
\DeclareOption{twoside}{%
    \PassOptionsToClass{twoside}{ctexbook}%
}
\newif\ifsdust@print \sdust@printfalse
\DeclareOption{print}{%
    \PassOptionsToClass{twoside}{ctexbook}%
    \sdust@printtrue%
}
%-
%-> Language
%-
\newif\ifsdust@plain \sdust@plainfalse
\DeclareOption{scheme=plain}{% enable plain writing style
    \PassOptionsToClass{scheme=plain}{ctexbook}%
    \sdust@plaintrue%
}
%-
%-> Mainmatter page style tracking
%-
\newif\ifsdust@inmainmatter \sdust@inmainmatterfalse
\newif\ifsdust@inlistmatter \sdust@inlistmatterfalse
\newif\ifsdust@intablefontscope \sdust@intablefontscopefalse
%-
%-> Draft version info
%-
\newif\ifsdust@versioninfo \sdust@versioninfofalse
\DeclareOption{draftversion}{%
    \sdust@versioninfotrue%
}
%-
%-> Handle non-implemented options
%-
\DeclareOption*{%
    \PassOptionsToClass{\CurrentOption}{ctexbook}%
}
%-
%-> Terminates all options processing
%-
\ProcessOptions\relax%
%---------------------------------------------------------------------------%
%->> Load class information
%---------------------------------------------------------------------------%
\LoadClass[UTF8,a4paper,zihao=-4]{ctexbook}%
\@ifclasslater{ctexbook}{2017/01/01}{}{%
    \ClassError{sdustthesis}{ctex >= 2017/01/01 is required ...}{}%
}
%---------------------------------------------------------------------------
%->> Set local fonts
%---------------------------------------------------------------------------
% 标记已由文档类配置本地字体，避免 artratex.sty 覆盖正文字体设置
\newif\ifsdust@localfonts \sdust@localfontstrue
% 字体路径可通过配置文件 Style/sdustthesis.cfg 覆盖
\def\sdust@font@path{Fonts/latex-chinese-fonts}

\setCJKmainfont[
    Path=\sdust@font@path/chinese/宋体/,
    Extension=.ttc,
    UprightFont=SimSun,
    AutoFakeBold=4
]{SimSun}
\setCJKsansfont[
    Path=\sdust@font@path/chinese/黑体/,
    Extension=.ttf,
    UprightFont=STHeiti,
    AutoFakeBold=2
]{STHeiti}
\setCJKmonofont[
    Path=\sdust@font@path/chinese/宋体/,
    Extension=.ttc,
    UprightFont=SimSun,
    BoldFont=SimSun
]{SimSun}
%---------------------------------------------------------------------------
%->> Set English fonts using local Times New Roman & Courier New
%---------------------------------------------------------------------------
\setmainfont[
    Path=\sdust@font@path/english/Serif/,
    Extension=.ttf,
    UprightFont=TimesNewRoman,
    BoldFont=TimesNewRomanBold,
    ItalicFont=TimesNewRomanItalic,
    BoldItalicFont=TimesNewRomanBoldItalic
]{TimesNewRoman}
\setsansfont[
    Path=\sdust@font@path/english/Serif/,
    Extension=.ttf,
    UprightFont=TimesNewRoman,
    BoldFont=TimesNewRomanBold,
    ItalicFont=TimesNewRomanItalic,
    BoldItalicFont=TimesNewRomanBoldItalic
]{TimesNewRoman}
\setmonofont[
    Path=\sdust@font@path/english/Mono/,
    Extension=.ttf,
    UprightFont=CourierNew,
    BoldFont=CourierNewBold,
    ItalicFont=CourierNewItalic,
    BoldItalicFont=CourierNewBoldItalic
]{CourierNew}
%---------------------------------------------------------------------------
%->> Define additional font families
%---------------------------------------------------------------------------
% 统一使用本地字体定义所有中文字体族，确保在 fontset=none 下不依赖系统或 Fandol 字体
\newCJKfontfamily\songtilocal[
    Path=\sdust@font@path/chinese/宋体/,
    Extension=.ttc,
    UprightFont=SimSun,
    AutoFakeBold=4
]{SimSun}
\newCJKfontfamily\heitilocal[
    Path=\sdust@font@path/chinese/黑体/,
    Extension=.ttf,
    UprightFont=STHeiti,
    AutoFakeBold=2
]{STHeiti}
\newCJKfontfamily\lishulocal[
    Path=\sdust@font@path/chinese/隶书/,
    Extension=.ttf
]{LiSu}
\newCJKfontfamily\kaitilocal[
    Path=\sdust@font@path/chinese/楷体/,
    Extension=.ttf
]{Kaiti}
\newCJKfontfamily\fangsonglocal[
    Path=\sdust@font@path/chinese/仿宋体/,
    Extension=.ttf
]{FangSong}

% 华文新魏（用于第二封面“山东科技大学”校名）：
% 本仓库已随模板附带 Fonts/extra/STXINWEI.TTF，按三层策略自动解析：
% 1) 优先加载仓库内置的 Fonts/extra/STXINWEI.TTF（或 STXinwei.ttf）
% 2) 回退至系统已安装的 STXinwei 字体（Windows/macOS 常见）
% 3) 最终回退至子模块内的隶书 LiSu.ttf 并输出提示警告
\IfFileExists{Fonts/extra/STXINWEI.TTF}{%
    \newCJKfontfamily\hwyy[Path=Fonts/extra/,Extension=.TTF]{STXINWEI}%
}{%
    \IfFileExists{Fonts/extra/STXinwei.ttf}{%
        \newCJKfontfamily\hwyy[Path=Fonts/extra/,Extension=.ttf]{STXinwei}%
    }{%
        \IfFontExistsTF{STXinwei}{%
            \newCJKfontfamily\hwyy{STXinwei}%
        }{%
            \ClassWarning{sdustthesis}{%
                Font 'STXinwei' (华文新魏) not found; falling back to LiSu.ttf.^^J%
                To use STXinwei on Cover 2, place STXINWEI.TTF in Fonts/extra/ or install it system-wide%
            }%
            \newcommand{\hwyy}{\lishulocal}%
        }%
    }%
}

% 统一提供并重定义中文字体命令（兼容 fontset=none 及其他 fontset 选项）
\providecommand{\songti}{}
\renewcommand{\songti}{\songtilocal}
\providecommand{\heiti}{}
\renewcommand{\heiti}{\heitilocal}
\providecommand{\lishu}{}
\renewcommand{\lishu}{\lishulocal}
\providecommand{\kaiti}{}
\renewcommand{\kaiti}{\kaitilocal}
\providecommand{\kaishu}{}
\renewcommand{\kaishu}{\kaitilocal}
\providecommand{\fangsong}{}
\renewcommand{\fangsong}{\fangsonglocal}
%---------------------------------------------------------------------------%
%->> Required packages
%---------------------------------------------------------------------------%
\RequirePackage{ifxetex}% LaTeX engine detection
\RequirePackage{etoolbox}% a toolbox of programming facilities
% \RequirePackage{times}% Times New Roman font for English text (use fontspec instead)
\RequirePackage{fancyhdr}% for headers and footers
\RequirePackage{caption}% for caption formatting
\RequirePackage{array}% for table formatting
\RequirePackage{lastpage}% reference the final page number
\newcommand{\sdustifstreq}{\expandafter\ifstrequal\expandafter}% expansion control
\newcommand{\sdustifstrbk}{\expandafter\ifblank\expandafter}% expansion control
\RequirePackage{expl3}% LaTeX3 programming environment
\ExplSyntaxOn
\newcommand{\sdustlntotab}[2][1pt]{% convert lines into table lines
    \seq_set_split:NnV \l_tmpa_seq {\\} {#2}
    \clist_set_from_seq:NN \l_tmpa_clist \l_tmpa_seq
    \clist_clear:N \l_tmpb_clist
    \clist_map_inline:Nn \l_tmpa_clist
      {%
        \clist_put_right:Nn \l_tmpb_clist 
          { \ulenhance[#1]{\ulextend{##1}} }
      }
    %\clist_show:N\l_tmpb_clist% show the content of comma list
    \clist_use:Nn \l_tmpb_clist { \\ & }
}
\ExplSyntaxOff  % 显式关闭 LaTeX3 语法作用域
%---------------------------------------------------------------------------%
%->> Load class configuration
%---------------------------------------------------------------------------%
\AtEndOfPackage{% class cfg loaded after package to make preamble commands take effect
    \makeatletter
    \InputIfFileExists{Style/sdustthesis.cfg}{}{}
    \makeatother
}
%---------------------------------------------------------------------------%
%->> Page layout
%---------------------------------------------------------------------------%
%- use \topmargin insead of \voffset to shift the complete text vertically
%- use \<odd|even>sidemargin insead of \hoffset to shift text horizontally
%- part one -- horizontal widths
%- left side width + textwidth + right side width = paperwidth
%- binding side width + textwidth + nonbinding side width = paperwidth
%- binding side width of [odd, even] page = [left, right] side width
%- left side width of [odd, even] page = 1.0in (fixed) + hoffset + [odd, even]sidemargin
%- assuming A4 paper (210mm x 297mm)
% 布局参数可通过配置文件 Style/sdustthesis.cfg 覆盖
% 默认布局：文本宽度 154mm，文本高度 246.2mm（符合 A4 纸和格式要求）
\ifcsname sdust@layout@textwidth\endcsname
    \setlength{\textwidth}{\sdust@layout@textwidth}
\else
    \setlength{\textwidth}{154mm}
\fi

\setlength{\hoffset}{0mm}% set horizontal offset
% \ifsdust@print% if print layout enabled
%     \setlength{\oddsidemargin}{12.6mm}% binding side margin
%     \setlength{\evensidemargin}{0mm}% ensure uniform binding side width for printing
% \else
%     \setlength{\oddsidemargin}{6.3mm}% left side margin
%     \setlength{\evensidemargin}{6.3mm}% ensure uniform left side width for EThesis
% \fi
\setlength{\marginparwidth}{35pt}% width of margin notes
\setlength{\marginparsep}{10pt}% width of space between body text and margin notes
%- part two -- vertical heights
%- top height + textheight + bottom height = paperheight
%- top height = 1.0in (fixed) + voffset + topmargin + headheight + headsep
\ifcsname sdust@layout@textheight\endcsname
    \setlength{\textheight}{\sdust@layout@textheight}
\else
    \setlength{\textheight}{246.2mm}
\fi

\setlength{\voffset}{0mm}% set vertical offset
\setlength{\topmargin}{-10.4mm}% vertical margin above header
\setlength{\headheight}{12pt}% header height
\setlength{\headsep}{17.5pt}% vertical margin between header and body text
\setlength{\footskip}{10.4mm}% vertical margin between footer and body text
%- specifies the amount of space between paragraphs.
\setlength{\parskip}{0.5ex plus 0.25ex minus 0.25ex}
%- line spacing: 宋体小4号，行距固定值20磅
\zihao{-4}
\setlength{\baselineskip}{20pt}
\raggedbottom% prevent adding vertical white space in strange places
%- default pagestyle is page number at bottom without headers and footers
\pagestyle{plain}
%---------------------------------------------------------------------------
%->> Table and caption formatting
%---------------------------------------------------------------------------
%- 表格标题格式设置：中文宋体5号字，单倍行距，居中；英文Times New Roman 5号字
\captionsetup{
    labelfont = normal,
    textfont = normal,
    justification = centering,
    font = normal,
    skip = 6pt % 表格/图片标题与内容之间的间距
}
%- 重新定义表格和图片标题，确保使用宋体5号字，单倍行距（固定值12磅）
\DeclareCaptionFont{zihao5}{\zihao{5}\setlength{\baselineskip}{12pt}\selectfont}
%- 定义带行距的 caption 字体（5号字，固定值12磅）
\DeclareCaptionFont{zihao5fixed}{\zihao{5}\setlength{\baselineskip}{12pt}\selectfont}
\captionsetup[table]{
    font = zihao5,
    position = above % 表格标题在表格上方
}
\captionsetup[figure]{
    font = zihao5,
    position = below % 图片标题在图片下方
}
%- 双语标题格式设置（bicaption 包的 bi-first/bi-second 也使用5号字，单倍行距）
\AtBeginDocument{%
    \DeclareBiCaptionSeparator{onelineskip}{\vspace{-3pt}}% 定义自定义分隔符
    \captionsetup[bi-first]{labelfont=zihao5,textfont=zihao5}%
    \captionsetup[bi-second]{labelfont=zihao5,textfont=zihao5}%
    \SetCaptionDefault{biseparator}{onelineskip}% 设置中英文题注间距为单倍行距
}
%->> 题注手动换行命令
%- 题注过长时，TeX 自动换行后末行可能只剩一两个词，版面显得突兀。此时可在
%- 合适位置插入 \capbreak 强制换行，使末行内容均衡（如“……under different\capbreak
%- parameter configurations”）。
%- \texorpdfstring 保证该命令在 PDF 书签中退化为空串（否则 hyperref 会报
%- "Token not allowed in a PDF string"）；\newline 在图表目录的 longtable 单元格
%- 中同样可以安全换行。
\ifdefined\texorpdfstring
    \newcommand{\capbreak}{\texorpdfstring{\newline}{}}%
\else
    \newcommand{\capbreak}{\newline}%
\fi
%- 表格内容格式设置（表中文字字号小于正文字号）
\newenvironment{tablenormalsize}{
    \par\setlength{\parskip}{0pt}\setlength{\baselineskip}{18pt}
    \zihao{5}% 5号字，小于正文字号（小4号）
}{
    \par
}
%- 仅正文表格环境中的 tabular/tabular* 使用 5号字，避免影响封面、声明页等前置部分
\AtBeginDocument{%
    \AtBeginEnvironment{table}{\sdust@intablefontscopetrue}%
    \AtEndEnvironment{table}{\sdust@intablefontscopefalse}%
    \AtBeginEnvironment{table*}{\sdust@intablefontscopetrue}%
    \AtEndEnvironment{table*}{\sdust@intablefontscopefalse}%
    \AtBeginEnvironment{longtable}{\sdust@intablefontscopetrue\zihao{5}\setlength{\baselineskip}{15pt}\selectfont}%
    \AfterEndEnvironment{longtable}{\sdust@intablefontscopefalse}%
    \AtBeginEnvironment{tabular}{\ifsdust@intablefontscope\zihao{5}\setlength{\baselineskip}{15pt}\selectfont\fi}%
    \AtBeginEnvironment{tabular*}{\ifsdust@intablefontscope\zihao{5}\setlength{\baselineskip}{15pt}\selectfont\fi}%
}
%- 图片内容格式设置（图中文字字号小于正文字号）
\newenvironment{figurenormalsize}{
    \par\setlength{\parskip}{0pt}\setlength{\baselineskip}{18pt}
    \zihao{5}% 5号字，小于正文字号（小4号）
}{
    \par
}
%---------------------------------------------------------------------------%
%->> Algorithm environment formatting
%---------------------------------------------------------------------------%
%- 算法编号格式：采用「章-序」形式（如 算法 2-1），且每章重新开始计数
%- 算法题注字号：与算法正文一致，统一使用五号字（单倍行距，固定值12磅）
%- 说明：algorithm 宏包由 artratex.sty 载入，须在 \begin{document} 之后设置
\AtBeginDocument{%
    \renewcommand{\thealgorithm}{\thechapter-\arabic{algorithm}}%
    \@addtoreset{algorithm}{chapter}%
    \captionsetup[algorithm]{font=zihao5}%
    %- 算法正文统一使用五号字，保证与算法题注字号一致
    \AtBeginEnvironment{algorithm}{\small}%
}
%---------------------------------------------------------------------------%
%->> Style control commands
%---------------------------------------------------------------------------%
%- redefine cleardoublepage to have page style argument
\renewcommand{\cleardoublepage}[1][plain]{%
    \clearpage\if@twoside\ifodd\c@page\else%
    \thispagestyle{#1}%
    \hbox{}\newpage\if@twocolumn\hbox{}\newpage\fi\fi\fi%
}
%- underline
\ifxetex%
    \RequirePackage{ulem}%
\else%
    \RequirePackage{ulem}%
\fi
\newcommand{\ulunify}[1]{\uline{#1}}% unified name
\newcommand{\ulenhance}[2][1pt]{% enhanced underline
    \def\ULthickness{#1}% set thickness
    \setlength{\ULdepth}{0.5em}% set depth
    \expandafter\ulunify\expandafter{#2}% linebreak fix
}
\newcommand{\ulhshift}{0pt}% horizontal shift on underline (centered cleanly without manual padding)
\newcommand{\ulextend}[2][150pt]{% extend underline length
    \hbox to #1{\hfill\hspace*{\ulhshift}#2\hfill}}
%---------------------------------------------------------------------------%
%->> Titlepage
%---------------------------------------------------------------------------%
%-
%-> Chinese item commands
%-
\def\sdust@value@ch@confidential{}
\newcommand{\confidential}[1]{\def\sdust@value@ch@confidential{#1}}
\def\sdust@value@ch@orderid{}
\newcommand{\orderid}[1]{\def\sdust@value@ch@orderid{#1}}
\def\sdust@value@ch@schoolid{}
\newcommand{\schoolid}[1]{\def\sdust@value@ch@schoolid{#1}}
\def\sdust@value@ch@classid{}
\newcommand{\classid}[1]{\def\sdust@value@ch@classid{#1}}
\def\sdust@value@ch@udc{}
\newcommand{\udc}[1]{\def\sdust@value@ch@udc{#1}}
\def\sdust@value@ch@schoollogo{}
\newcommand{\schoollogo}[2][]{\def\sdust@value@ch@schoollogo{\sdustifstrbk{#1}{\zihao{-2}\bfseries\sffamily #2}{\includegraphics[#1]{#2}}}}
\def\sdust@value@ch@title{}
\def\sdust@value@ch@titlemark{}
\renewcommand{\title}[2][\sdust@value@ch@title]{%
    \def\sdust@value@ch@title{#2}
    %\def\sdust@value@ch@titlemark{\MakeUppercase{#1}}}
    \def\sdust@value@ch@titlemark{#1}}
\def\sdust@value@ch@titleforbackmatter{}
\newcommand{\titleforbackmatter}[1]{\def\sdust@value@ch@titleforbackmatter{#1}}
\def\sdust@value@ch@author{}
\renewcommand{\author}[1]{\def\sdust@value@ch@author{#1}}
\def\sdust@value@ch@advisor{}
\newcommand{\advisor}[1]{\def\sdust@value@ch@advisor{#1}}
\def\sdust@value@ch@advisortitle{}
\newcommand{\advisortitle}[1]{\def\sdust@value@ch@advisortitle{#1}}
\def\sdust@value@ch@advisors{}
\newcommand{\advisors}[1]{\long\def\sdust@value@ch@advisors{#1}}
\def\sdust@value@ch@degree{}
\newcommand{\degree}[1]{\def\sdust@value@ch@degree{#1}}
\def\sdust@value@ch@degreetype{}
\newcommand{\degreetype}[1]{\def\sdust@value@ch@degreetype{#1}}
\def\sdust@value@ch@subject{}
\newcommand{\subject}[1]{\def\sdust@value@ch@subject{#1}}
\def\sdust@value@ch@major{}
\newcommand{\major}[1]{\def\sdust@value@ch@major{#1}}
\def\sdust@value@ch@institute{}
\newcommand{\institute}[1]{\long\def\sdust@value@ch@institute{#1}}
\def\sdust@value@ch@school{}
\newcommand{\school}[1]{\def\sdust@value@ch@school{#1}}
\def\sdust@value@ch@orginization{}
\newcommand{\orginization}[1]{\def\sdust@value@ch@orginization{#1}}
\def\sdust@value@ch@completedate{}
\newcommand{\completedate}[1]{\def\sdust@value@ch@completedate{#1}}
\def\sdust@value@ch@submitdate{}
\newcommand{\submitdate}[1]{\def\sdust@value@ch@submitdate{#1}}
\def\sdust@value@ch@studydatefrom{}
\newcommand{\studydatefrom}[1]{\def\sdust@value@ch@studydatefrom{#1}}
\def\sdust@value@ch@studydateto{}
\newcommand{\studydateto}[1]{\def\sdust@value@ch@studydateto{#1}}
\def\sdust@value@ch@date{}
\renewcommand{\date}[1]{\def\sdust@value@ch@date{#1}}
%- 新增的字段定义
\def\sdust@value@ch@entrancedate{}
\newcommand{\entrancedate}[1]{\def\sdust@value@ch@entrancedate{#1}}
\def\sdust@value@ch@majordir{}
\newcommand{\majordir}[1]{\def\sdust@value@ch@majordir{#1}}
\def\sdust@value@ch@replydate{}
\newcommand{\replydate}[1]{\def\sdust@value@ch@replydate{#1}}
\def\sdust@value@ch@replychair{}
\newcommand{\replychair}[1]{\def\sdust@value@ch@replychair{#1}}
\def\sdust@value@ch@replycommittee{}
\newcommand{\replycommittee}[1]{\def\sdust@value@ch@replycommittee{#1}}
\def\sdust@value@ch@replycommitteeforbackmatter{}
\newcommand{\replycommitteeforbackmatter}[1]{\def\sdust@value@ch@replycommitteeforbackmatter{#1}}
%-
%-> Additional thesis data-set item commands
%- These values are normally set in Tex/Frontinfo.tex and reused by
%- the degree-thesis data-set table in Tex/Backmatter.tex.
\def\sdust@value@ch@keywords{}
\newcommand{\setkeywords}[1]{\def\sdust@value@ch@keywords{#1}}
\def\sdust@value@ch@funding{}
\newcommand{\funding}[1]{\def\sdust@value@ch@funding{#1}}
\def\sdust@value@ch@coverfunding{}
\newcommand{\coverfunding}[1]{\def\sdust@value@ch@coverfunding{#1}}
\def\sdust@value@ch@coverdate{}
\newcommand{\coverdate}[1]{\def\sdust@value@ch@coverdate{#1}}
\def\sdust@value@ch@studentid{}
\newcommand{\studentid}[1]{\def\sdust@value@ch@studentid{#1}}
\def\sdust@value@ch@studyperiod{}
\newcommand{\studyperiod}[1]{\def\sdust@value@ch@studyperiod{#1}}
\def\sdust@value@ch@degreeyear{}
\newcommand{\degreeyear}[1]{\def\sdust@value@ch@degreeyear{#1}}
\def\sdust@value@ch@totalpages{}
\newcommand{\totalpages}[1]{\def\sdust@value@ch@totalpages{#1}}
\def\sdust@value@ch@degreegrantingunit{}
\newcommand{\degreegrantingunit}[1]{\def\sdust@value@ch@degreegrantingunit{#1}}
\def\sdust@value@ch@degreegrantingcode{}
\newcommand{\degreegrantingcode}[1]{\def\sdust@value@ch@degreegrantingcode{#1}}
\def\sdust@value@ch@trainingunit{}
\newcommand{\trainingunit}[1]{\def\sdust@value@ch@trainingunit{#1}}
\def\sdust@value@ch@trainingunitcode{}
\newcommand{\trainingunitcode}[1]{\def\sdust@value@ch@trainingunitcode{#1}}
\def\sdust@value@ch@trainingaddress{}
\newcommand{\trainingaddress}[1]{\def\sdust@value@ch@trainingaddress{#1}}
\def\sdust@value@ch@postcode{}
\newcommand{\postcode}[1]{\def\sdust@value@ch@postcode{#1}}
\def\sdust@value@ch@thesislanguage{}
\newcommand{\thesislanguage}[1]{\def\sdust@value@ch@thesislanguage{#1}}
%-
%-> English item commands
%-
\def\sdust@value@en@title{}
\def\sdust@value@en@titlemark{}
\newcommand{\TITLE}[2][\sdust@value@en@title]{%
    \def\sdust@value@en@title{#2}
    %\def\sdust@value@en@titlemark{\MakeUppercase{#1}}}
    \def\sdust@value@en@titlemark{#1}}
\def\sdust@value@en@titleforbackmatter{}
\newcommand{\TITLEforbackmatter}[1]{\def\sdust@value@en@titleforbackmatter{#1}}
\def\sdust@value@en@author{}
\newcommand{\AUTHOR}[1]{\def\sdust@value@en@author{#1}}
\def\sdust@value@en@advisor{}
\newcommand{\ADVISOR}[1]{\def\sdust@value@en@advisor{#1}}
\def\sdust@value@en@degree{}
\newcommand{\DEGREE}[1]{\edef\sdust@value@en@degree{\zap@space#1 \@empty}}% expand and remove space
\def\sdust@value@en@degreetype{}
\newcommand{\DEGREETYPE}[1]{\def\sdust@value@en@degreetype{#1}}
\def\sdust@value@en@thesistype{}
\newcommand{\THESISTYPE}[1]{\def\sdust@value@en@thesistype{#1}}
\def\sdust@value@en@major{}
\newcommand{\MAJOR}[1]{\def\sdust@value@en@major{#1}}
\def\sdust@value@en@institute{}
\newcommand{\INSTITUTE}[1]{\def\sdust@value@en@institute{#1}}
\def\sdust@value@en@school{}
\newcommand{\SCHOOL}[1]{\def\sdust@value@en@school{#1}}
\def\sdust@value@en@date{}
\newcommand{\DATE}[1]{\def\sdust@value@en@date{#1}}
%-
%-> Detect and adjust items
%-
\AtEndPreamble{%
    \sdustifstreq{\sdust@value@en@degree}{Bachelor}{%
        \def\sdust@value@ch@degree{学士}%
        \def\sdust@label@ch@thesis{\sdust@label@ch@thesis@bac}%
        \def\sdust@label@ch@author{\sdust@label@ch@author@bac}%
        \def\sdust@label@ch@major{\sdust@label@ch@major@bac}%
        \def\sdust@label@ch@majordir{\sdust@label@ch@majordir@bac}%
        \def\sdust@label@ch@institute{\sdust@label@ch@institute@bac}%
        \def\sdust@value@en@thesistype{\sdust@value@en@thesistype@bac}%
        \def\sdust@label@en@datacollection{\sdust@label@en@datacollection@bac}%
        \def\maketitle{\maketitle@xpdc}
        \def\MAKETITLE{\MAKETITLE@xpdc}
    }{%
    \sdustifstreq{\sdust@value@en@degree}{Master}{%
        \def\sdust@value@ch@degree{硕士}%
        \def\sdust@label@ch@thesis{\sdust@label@ch@thesis@mas}%
        \def\sdust@label@ch@author{\sdust@label@ch@author@mas}%
        \def\sdust@label@ch@major{\sdust@label@ch@major@mas}%
        \def\sdust@label@ch@majordir{\sdust@label@ch@majordir@mas}%
        \def\sdust@label@ch@institute{\sdust@label@ch@institute@mas}%
        \def\sdust@value@en@thesistype{\sdust@value@en@thesistype@mas}%
        \def\sdust@label@en@datacollection{\sdust@label@en@datacollection@mas}%
        \def\maketitle{\maketitle@xpdc}
        \def\MAKETITLE{\MAKETITLE@xpdc}
    }{%
    \sdustifstreq{\sdust@value@en@degree}{Doctor}{%
        \def\sdust@value@ch@degree{博士}%
        \def\sdust@label@ch@thesis{\sdust@label@ch@thesis@doc}%
        \def\sdust@label@ch@author{\sdust@label@ch@author@doc}%
        \def\sdust@label@ch@major{\sdust@label@ch@major@doc}%
        \def\sdust@label@ch@majordir{\sdust@label@ch@majordir@doc}%
        \def\sdust@label@ch@institute{\sdust@label@ch@institute@doc}%
        \def\sdust@value@en@thesistype{\sdust@value@en@thesistype@doc}%
        \def\sdust@label@en@datacollection{\sdust@label@en@datacollection@doc}%
        \def\maketitle{\maketitle@xpdc}
        \def\MAKETITLE{\MAKETITLE@xpdc}
    }{%
    \sdustifstreq{\sdust@value@en@degree}{Postdoctor}{%
        \def\sdust@value@ch@degree{博士后}%
        \def\sdust@label@ch@thesis{\sdust@label@ch@thesis@pdc}%
        \def\sdust@label@ch@author{\sdust@label@ch@author@pdc}%
        \def\sdust@label@ch@major{\sdust@label@ch@major@pdc}%
        \def\sdust@label@ch@institute{\sdust@label@ch@institute@pdc}%
        \def\sdust@value@en@thesistype{\sdust@value@en@thesistype@pdc}%
        \def\sdust@label@en@datacollection{\sdust@label@en@datacollection@pdc}%
        \def\maketitle{\maketitle@pdc}
        \def\MAKETITLE{\MAKETITLE@pdc}
    }{%
        \ClassWarning{sdustthesis}{Invalid value of '\string\DEGREE', please check the spelling}%
    }}}}%
}
%-
%-> Define Chinese style
%-

\newcommand{\maketitle@xpdc}{%
    \cleardoublepage
    \thispagestyle{empty}
    \begin{center}
        \linespread{1.5}
        \zihao{4} % \bfseries
        \def\tabcolsep{1pt}
        \def\arraystretch{1.3}
        \begin{tabular}{>{\zihao{4}\selectfont}l@{\qquad\qquad\qquad}>{\zihao{4}\selectfont}l}
            \sdust@label@ch@classid  \ulenhance[1.2pt]{\ulextend[90pt]{\sdust@value@ch@classid}} & \sdust@label@ch@schoolid  \ulenhance[1.2pt]{\ulextend[100pt]{\sdust@value@ch@schoolid}} \\
            \sdust@label@ch@udc  \ulenhance[1.2pt]{\ulextend[130pt]{\sdust@value@ch@udc}} & \sdust@label@ch@confidential  \ulenhance[1.2pt]{\ulextend[100pt]{\sdust@value@ch@confidential}}
        \end{tabular}

        % \hfill{} \sdustifstrbk{\sdust@value@ch@confidential}{}{\sdust@label@ch@confidential \ulenhance{\ulextend[50pt]{\hspace*{-\ulhshift}\zihao{5}\sdust@value@ch@confidential}}}

        \vspace*{\stretch{8}}

        % {\sdust@value@ch@schoollogo}


        {\zihao{-0}\hwyy {\sdust@value@ch@school}}
        
        \vspace*{\stretch{1.6}}

        {\zihao{1}\lishu {\sdust@label@ch@thesis}}

        \vspace*{\stretch{9}}

        {\zihao{-2}\bfseries\sffamily {\sdust@value@ch@title}}

        \vspace*{\stretch{1}}

        {\zihao{3} {\sdust@value@en@title}}

        \vspace*{\stretch{1}}

        \sffamily
        \def\tabcolsep{1pt}
        \renewcommand{\arraystretch}{1.5}
        \begin{tabular}{>{\zihao{4}\selectfont}l@{\quad}>{\zihao{4}\selectfont}l}
            \sdust@label@ch@author  \ulenhance[1.2pt]{\ulextend[120pt]{\sdust@value@ch@author}} & \sdust@label@ch@entrancedate  \ulenhance[1.2pt]{\ulextend[140pt]{\sdust@value@ch@entrancedate}} \\
            \sdust@label@ch@advisor  \ulenhance[1.2pt]{\ulextend[120pt]{\sdust@value@ch@advisor}} & \sdust@label@ch@advisortitle  \ulenhance[1.2pt]{\ulextend[140pt]{\sdust@value@ch@advisortitle}} \\
            \sdust@label@ch@degree  \ulenhance[1.2pt]{\ulextend[120pt]{\sdust@value@ch@degreetype\sdust@value@ch@degree}} & \sdust@label@ch@institute  \ulenhance[1.2pt]{\ulextend[140pt]{\sdust@value@ch@institute}} \\
            \sdust@label@ch@major  \ulenhance[1.2pt]{\ulextend[120pt]{\sdust@value@ch@major}} & \sdust@label@ch@majordir  \ulenhance[1.2pt]{\ulextend[140pt]{\sdust@value@ch@majordir}} \\
            \sdust@label@ch@replydate  \ulenhance[1.2pt]{\ulextend[120pt]{\sdust@value@ch@replydate}} & \sdust@label@ch@replychair  \ulenhance[1.2pt]{\ulextend[100pt]{\sdust@value@ch@replychair}} \\
            \multicolumn{2}{l}{\sdust@label@ch@replycommittee \ulenhance[1.2pt]{\ulextend[290pt]{\sdust@value@ch@replycommittee}}} \\
            \multicolumn{2}{l}{\sdust@label@ch@submitdate \ulenhance[1.2pt]{\ulextend[300pt]{\sdust@value@ch@submitdate}}}
        \end{tabular}

        % \vspace*{\stretch{4}}

        % {\sdust@value@ch@date}

        \vspace*{\stretch{4}}
    \end{center}
    \clearpage
    \if@twoside
        \thispagestyle{empty}
        \ifsdust@versioninfo
            \vspace*{\stretch{1}}
            \begin{footnotesize}
                \noindent
                Draft Version (\today)
            \end{footnotesize}
        \fi
        \cleardoublepage[empty]
    \else
        \ifsdust@versioninfo
            \thispagestyle{empty}
            \vspace*{\stretch{1}}
            \begin{footnotesize}
                \noindent
                Draft Version (\today)
            \end{footnotesize}
            \cleardoublepage[empty]
        \fi
    \fi
    \ifsdust@print%
        \hypersetup{% set hyperlinks
            hidelinks,% remove link color and border
        }
    \fi
}
\newcommand{\maketitle@pdc}{%
    \cleardoublepage
    \thispagestyle{empty}
    \begin{center}

        \vspace*{30pt}

        \linespread{2.0}
        \zihao{4}

        \makebox[3.0em][s]{\sdust@label@ch@classid} \ulenhance{\ulextend[6em]{\zihao{5}\sdust@value@ch@classid}} \hfill{} \sdust@label@ch@confidential \ulenhance{\ulextend[6em]{\zihao{5}\sdust@value@ch@confidential}}

        \makebox[3.0em][s]{\sdust@label@ch@udc} \ulenhance{\ulextend[6em]{\zihao{5}\sdust@value@ch@udc}} \hfill{} \sdust@label@ch@orderid \ulenhance{\ulextend[6em]{\zihao{5}\sdust@value@ch@orderid}}

        \vspace*{\stretch{6}}

        {\ziju{1.5}\sdust@value@ch@schoollogo}

        \vspace*{\stretch{1}}

        {\zihao{-2}\bfseries\sffamily{\ziju{0.5}\sdust@label@ch@thesis}}

        \vspace*{\stretch{3}}

        {\zihao{-3} \ulenhance[1.5pt]{\sdust@value@ch@title}}

        \vspace*{\stretch{2.5}}

        \sdust@value@ch@author

        \vspace*{\stretch{2.5}}

        \def\tabcolsep{1pt}
        \def\arraystretch{1.3}
        \begin{tabular}{l@{\quad}c}
            \sdust@label@ch@completedate & \ulenhance{\ulextend[200pt]{\sdust@value@ch@completedate}}\\
            \sdust@label@ch@submitdate & \ulenhance{\ulextend[200pt]{\sdust@value@ch@submitdate}}\\
        \end{tabular}

        \vspace*{\stretch{2}}

        \sdust@value@ch@institute

        \sdust@value@ch@date

        \vspace*{\stretch{4}}
    \end{center}
    \clearpage
    \if@twoside
      \thispagestyle{empty}
      \cleardoublepage[empty]
    \fi
    \ifsdust@print%
        \hypersetup{% set hyperlinks
            hidelinks,% remove link color and border
        }
    \fi
}
%-
%-> Define English style
%-
\newcommand{\MAKETITLE@xpdc}{%
    \cleardoublepage
    \thispagestyle{empty}
    \begin{center}
        \linespread{1.6}
        \zihao{4}\bfseries

        \vspace*{50pt}

        {\zihao{-3}\bfseries \ulenhance[1.5pt]{\sdust@value@en@title}}

        \vspace*{\stretch{3}}

        {\sdust@label@en@statement}

        {By}

        {\sdust@value@en@author}

        {\sdust@value@en@advisor}

        \vspace*{\stretch{3}}

        {\sdust@value@en@institute}

        \vspace*{\stretch{1}}

        {\sdust@value@en@date}

        \vspace*{\stretch{3}}
    \end{center}
    \clearpage
    \if@twoside
      \thispagestyle{empty}
      \cleardoublepage[empty]
    \fi
}
\newcommand{\MAKETITLE@pdc}{%
    \cleardoublepage
    \thispagestyle{empty}
    \begin{center}
        \linespread{2.0}
        \zihao{4}

        \vspace*{50pt}

        {\zihao{3} \sdust@value@ch@title}

        \vspace*{\stretch{3}}

        {\zihao{-3} \sdust@value@en@title}

        \vspace*{\stretch{3}}

        \def\tabcolsep{1pt}
        \def\arraystretch{1.3}
        \begin{tabular}{>{\zihao{4}\selectfont}l@{\quad}>{\zihao{4}\selectfont}l}
            \makebox[11em][s]{\sdust@label@ch@author} & \sdust@value@ch@author\\
            \makebox[11em][s]{\sdust@label@ch@subject} & \sdust@value@ch@subject\\
            \makebox[11em][s]{\sdust@label@ch@major} & \sdust@value@ch@major\\
        \end{tabular}

        \vspace*{\stretch{3}}

        \sdust@label@ch@studydatefrom \quad \sdust@value@ch@studydatefrom

        \sdust@label@ch@studydateto \quad \sdust@value@ch@studydateto

        \vspace*{\stretch{3}}

        \sdust@value@ch@orginization

        \sdust@value@ch@date

        \vspace*{\stretch{3}}
    \end{center}
    \clearpage
    \if@twoside
      \thispagestyle{empty}
      \cleardoublepage[empty]
    \fi
}
%---------------------------------------------------------------------------%
%->> Author's declaration
%---------------------------------------------------------------------------%
\newcommand{\makedeclaration}{%
    \cleardoublepage
    \thispagestyle{empty}
    {
        \linespread{1.333333}
        \zihao{-4}
        \kaiti

        \begin{center}
            {\zihao{-2}\bfseries\sffamily \sdust@label@ch@declare@rights}
        \end{center}

        {\sdust@value@ch@declare@rights}

        {\sdust@value@ch@declare@rule}


        \vspace*{3ex}

        \begin{tabular}{>{\zihao{-4}\selectfont}l>{\zihao{-4}\selectfont}l}
            \sdust@label@ch@declare@author & \sdust@label@ch@declare@advisor \\
            \sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{5em} & \sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \\
        \end{tabular}

        % {{\sdust@label@ch@declare@author \hspace*{14em} \sdust@label@ch@declare@advisor \hspace*{9em}}}

        % {{\sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{5em} \sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{2em}}}

        \vspace*{3ex}
    }
    \clearpage
    \if@twoside
        \thispagestyle{empty}
        \cleardoublepage[empty]
    \fi

    \cleardoublepage
    \thispagestyle{empty}
    {
        \linespread{1.333333}
        \zihao{-4}
        \kaiti

        \begin{center}
            {\zihao{-2}\bfseries\sffamily \sdust@label@ch@declare@creativity}
        \end{center}

        {\sdust@value@ch@declare@creativity}


        \vspace*{3ex}

        % \begin{tabular}{rr}
        %     \sdust@label@ch@declare@creativityauthor & \hspace*{5em} \\
        %     \sdust@label@ch@declare@datedetail & \hspace*{5em} \\
        % \end{tabular}

        {\hfill \sdust@label@ch@declare@creativityauthor \hspace*{5em}}

        {\hfill \sdust@label@ch@declare@datedetail \hspace*{5em}}

        % {{\sdust@label@ch@declare@author \hspace*{14em} \sdust@label@ch@declare@advisor \hspace*{9em}}}

        % {{\sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{5em} \sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{2em}}}

        \vspace*{3ex}
    }
    \clearpage
    \if@twoside
        \thispagestyle{empty}
        \cleardoublepage[empty]
    \fi

    \cleardoublepage
    \thispagestyle{empty}
    {
        \linespread{1.333333}
        \zihao{-4}
        \kaiti

        \begin{center}
            {\zihao{-2}\bfseries\sffamily \sdust@label@ch@declare@affirm}
        \end{center}

        {\sdust@value@ch@declare@affirm}


        \vspace*{3ex}

        % \begin{tabular}{rr}
        %     \sdust@label@ch@declare@creativityauthor & \hspace*{5em} \\
        %     \sdust@label@ch@declare@datedetail & \hspace*{5em} \\
        % \end{tabular}

        {\hfill \sdust@label@ch@declare@advisor \hspace*{5em}}

        {\hfill \sdust@label@ch@declare@date \hspace*{5em}}

        % {{\sdust@label@ch@declare@author \hspace*{14em} \sdust@label@ch@declare@advisor \hspace*{9em}}}

        % {{\sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{5em} \sdust@label@ch@declare@date \sdust@label@ch@declare@datedetail \hspace*{2em}}}

        \vspace*{3ex}
    }
    \clearpage
    \if@twoside
        \thispagestyle{empty}
        \cleardoublepage[empty]
    \fi
    % 删除 \restoregeometry，保持 frontmatter 的紧凑页边距
}
%---------------------------------------------------------------------------%
%->> New environments
%---------------------------------------------------------------------------%
%- define chinese keywords
%- \setkeywords stores the value for use in the data-set table.  The
%- original \keywords command remains usable in the abstract and also
%- updates the stored value for backwards compatibility.
\newcommand{\keywords}[1]{%
    \setkeywords{#1}%
    \vspace{\baselineskip}
    {\bfseries \sdust@label@ch@keywords} #1}
\newcommand{\printkeywords}{%
    \vspace{\baselineskip}
    {\bfseries \sdust@label@ch@keywords} \sdust@value@ch@keywords}
%- define engish keywords
\newcommand{\KEYWORDS}[1]{%
    \vspace{\baselineskip}
    {\bfseries \sdust@label@en@keywords} #1}
%---------------------------------------------------------------------------%
%->> Structure elements
%---------------------------------------------------------------------------%
\ifsdust@plain%
    \def\contentsname{\sdust@label@en@tocname}
    \def\listfigurename{\sdust@label@en@lsfigname}
    \def\listtablename{\sdust@label@en@lstabname}
    \def\bibname{\sdust@label@en@bibname}
    \def\refname{\sdust@label@en@bibname}
    \def\algname{\sdust@label@en@algname}
    \def\bibetal{\sdust@label@en@bibetal}
    \def\biband{\sdust@label@en@biband}
    \def\axiomname{\sdust@label@en@axiomname}
    \def\theoremname{\sdust@label@en@theoremname}
    \def\lemmaname{\sdust@label@en@lemmaname}
    \def\corollaryname{\sdust@label@en@corollaryname}
    \def\assertionname{\sdust@label@en@assertionname}
    \def\propositionname{\sdust@label@en@propositionname}
    \def\conjecturename{\sdust@label@en@conjecturename}
    \def\definitionname{\sdust@label@en@definitionname}
    \def\examplename{\sdust@label@en@examplename}
    \def\remarkname{\sdust@label@en@remarkname}
    \def\proofname{\sdust@label@en@proofname}
    \def\@title{\sdust@value@en@titlemark}
    \def\@author{\sdust@value@en@author}
\else
    \def\contentsname{\sdust@label@ch@tocname}
    \def\listfigurename{\sdust@label@ch@lsfigname}
    \def\listtablename{\sdust@label@ch@lstabname}
    \def\algname{\sdust@label@ch@algname}
    \def\bibname{\sdust@label@ch@bibname}
    \def\refname{\sdust@label@ch@bibname}
    \def\bibetal{\sdust@label@ch@bibetal}
    \def\biband{\sdust@label@ch@biband}
    \def\axiomname{\sdust@label@ch@axiomname}
    \def\theoremname{\sdust@label@ch@theoremname}
    \def\lemmaname{\sdust@label@ch@lemmaname}
    \def\corollaryname{\sdust@label@ch@corollaryname}
    \def\assertionname{\sdust@label@ch@assertionname}
    \def\propositionname{\sdust@label@ch@propositionname}
    \def\conjecturename{\sdust@label@ch@conjecturename}
    \def\definitionname{\sdust@label@ch@definitionname}
    \def\examplename{\sdust@label@ch@examplename}
    \def\remarkname{\sdust@label@ch@remarkname}
    \def\proofname{\sdust@label@ch@proofname}
    \def\@title{\sdust@value@ch@titlemark}
    \def\@author{\sdust@value@ch@author}
\fi
%---------------------------------------------------------------------------%
%->> Structure layout
%---------------------------------------------------------------------------%
%- 定义chapter居中控制开关
\newif\ifsdust@chaptercentered \sdust@chaptercenteredfalse
%- 设置chapter标题居中（同时设置段前0行段后0.5行）
\newcommand{\chaptercentered}{%
    \sdust@chaptercenteredtrue%
    \ctexset{chapter/format=\linespread{1.0}\zihao{-2}\heiti\bfseries\centering,chapter/beforeskip=0pt,chapter/afterskip=10pt}%
}
%- 设置chapter标题左对齐（同时设置段前段后0行）
\newcommand{\chapterleft}{%
    \sdust@chaptercenteredfalse%
    \ctexset{chapter/format=\linespread{1.0}\zihao{-2}\heiti\bfseries\raggedright,chapter/beforeskip=-10pt,chapter/afterskip=0pt}%
}
%- 根据当前文档部分返回对应的页面样式
\newcommand{\sdust@chapterpagestyle}{%
    \ifsdust@inlistmatter
        liststyle%
    \else\ifsdust@inmainmatter
        mainmatterstyle%
    \else
        plain%
    \fi\fi
}
%- chapter（默认左对齐，段前0行，段后0行）
\ctexset {
    chapter = {
        format = \linespread{1.0}\zihao{-2}\heiti\bfseries\raggedright,  % 中文黑体小2加粗，英文Times New Roman加粗，单倍行距，默认左对齐
        nameformat = {},
        titleformat = {},
        number = \arabic{chapter},
        name = {},  % 去掉"章"字
        numberformat = \rmfamily,
        aftername = \ ,  % 一个英文空格
        beforeskip = {0pt},  % 段前0行
        afterskip = {0pt},     % 段后0行（默认）
        pagestyle = \sdust@chapterpagestyle,  % 根据当前文档部分使用不同的页面样式
    }
}
%- section
\ctexset {
    section = {
        format = \setlength{\baselineskip}{20pt}\zihao{-3}\sffamily\mdseries\raggedright,  % 中文黑体小3不加粗，英文Times New Roman不加粗，行距固定值20磅
        numberformat = \rmfamily,
        aftername = \quad,
        beforeskip = {7.5pt},  % 段前0.5行
        afterskip = {7.5pt},   % 段后0.5行
    }
}
%- subsection
\ctexset {
    subsection = {
        format = \setlength{\baselineskip}{20pt}\zihao{4}\sffamily\mdseries\raggedright,  % 中文黑体4号不加粗，英文Times New Roman不加粗，行距固定值20磅
        numberformat = \rmfamily,
        aftername = \quad,
        beforeskip = {7pt},  % 段前0.5行
        afterskip = {7pt},   % 段后0.5行
    }
}
%- subsubsection
\ctexset {
    subsubsection = {
        format = \setlength{\baselineskip}{20pt}\zihao{-4}\sffamily\mdseries\raggedright,  % 中文无衬线小4号不加粗，英文Times New Roman不加粗
        numberformat = \rmfamily,
        aftername = \quad,
        beforeskip = {0pt},
        afterskip = {0pt},
    }
}
%- appendix
\ctexset {
    appendix = {
        %numbering = true|false,
        %number = \rmfamily\Alph{chapter},
    }
}


%---------------------------------------------------------------------------%
%->> Configure table of contents
%---------------------------------------------------------------------------%
%- the table of contents is specified by defining \l@chapter, \l@section, ...
%- most commands are then defined with the \@dottedtocline:
%- \@dottedtocline{⟨level⟩}{⟨indent⟩}{⟨numwidth⟩}{⟨title⟩}{⟨page⟩}
%- ⟨level⟩    an entry is produced only if ⟨level⟩ <= value of the tocdepth counter
%-            note, \chapter is level 0, \section is level 1, etc
%- ⟨indent⟩   indentation from the outer left margin of the start of the contents line
%- ⟨numwidth⟩ width of a box in which the section number is to go
%- <title>    title
%- <page>     page number

%- parameters for spacing and length in toc
\def\@dotsep{1.5mu}% separation between dots in mu units
\def\@pnumwidth{2em}% width of a box in which the page number is put
\def\@tocrmarg{2em}% right margin for multiple line entries, \@tocrmarg ≥ \@pnumwidth
\def\@chaptervspace{1ex}% vertical space between chapter titles

%- redefine dottedtocline from classes.dtx and latex.ltx
\renewcommand*{\@dottedtocline}[5]{% [<level>,<indent>,<numwidth>,<title>,<page>]
    \ifnum #1>\c@tocdepth \else
        \vskip \z@ \@plus.2\p@
        {\leftskip #2\relax \rightskip \@tocrmarg \parfillskip -\rightskip
        \parindent #2\relax\@afterindenttrue
        \interlinepenalty\@M
        \leavevmode \zihao{-4}\sffamily
        \@tempdima #3\relax
        \advance\leftskip \@tempdima \null\nobreak\hskip -\leftskip
        {#4}\nobreak
        \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}\hfill
        \nobreak
        \hb@xt@\@pnumwidth{\hfil\normalfont \normalcolor #5}%
        \par\penalty\@highpenalty}%
    \fi
}

%- redefine l@part from book.cls to add dotted toc line
\renewcommand*{\l@part}[2]{% [<title>,<page>]
    \ifnum \c@tocdepth >-2\relax
        \addpenalty{-\@highpenalty}%
        \addvspace{2.25em \@plus\p@}%
        \setlength\@tempdima{3em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            {\leavevmode
            \zihao{-4}\textrm #1
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \hb@xt@\@pnumwidth{\hss #2}}\par
            \nobreak
            \global\@nobreaktrue
            \everypar{\global\@nobreakfalse\everypar{}}%
        \endgroup
    \fi
}
%- redefine l@chapter from book.cls to add dotted toc line
%- 格式要求：黑体小4号，段前0.5行，段后0.5行，单倍行距
\renewcommand*{\l@chapter}[2]{% [<title>,<page>]
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        \vspace{6pt}% 段前0.5行
        \setlength\@tempdima{1.5em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            \leavevmode \linespread{1.0}\selectfont\zihao{-4}\heiti% 黑体小4号，单倍行距
            \advance\leftskip\@tempdima
            \hskip -\leftskip
            #1\nobreak
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
            \vspace{6pt}% 段后0.5行
            \penalty\@highpenalty
        \endgroup
    \fi
}

%- redefine l@section from book.cls to add dotted toc line
%- 格式要求：宋体小4，行距固定值20磅
\renewcommand*{\l@section}[2]{% [<title>,<page>]
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        \setlength\@tempdima{1em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            \leavevmode \setlength{\baselineskip}{20pt}\zihao{-4}\songti% 宋体小4，行距固定值20磅
            \leftskip \@tempdima
            \advance\leftskip\@tempdima
            #1\nobreak
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
            \penalty\@highpenalty
        \endgroup
    \fi
}
%- redefine indentation for others
% \renewcommand*\l@section{\@dottedtocline{1}{1em}{1.8em}}
\renewcommand*\l@subsection{\@dottedtocline{2}{2em}{2.8em}}
\renewcommand*\l@subsubsection{\@dottedtocline{3}{3em}{3.8em}}
\renewcommand*\l@paragraph{\@dottedtocline{4}{4em}{4.8em}}
\renewcommand*\l@subparagraph{\@dottedtocline{5}{5em}{5.8em}}
\renewcommand*\l@figure{\@dottedtocline{1}{1em}{1.8em}}
\renewcommand*\l@table{\@dottedtocline{1}{1em}{1.8em}}

%- 前置部分（图清单、表清单、变量注释表）的目录条目格式
%- 格式要求：黑体小4号，单倍行距，无段前段后间距
\newcommand*{\l@frontmatter}[2]{% [<title>,<page>]
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        \setlength\@tempdima{1.5em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            \leavevmode \linespread{1.0}\selectfont\zihao{-4}\heiti% 黑体小4号，单倍行距
            \advance\leftskip\@tempdima
            \hskip -\leftskip
            #1\nobreak
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
            \penalty\@highpenalty
        \endgroup
    \fi
}
%---------------------------------------------------------------------------
%->> Definition of list of figures (已废弃)
%---------------------------------------------------------------------------
% 注意：本模板使用 Python 脚本 (make_tables.py) 配合 latexmkrc 自动生成三列表格形式的图清单与表清单
% 以下旧版代码已废弃，保留仅供参考。请使用 Thesis.tex 中的自定义图表清单流程。
%
% \let\latexcontentsline\contentsline
% \renewcommand\listoffigures{%
%     \chapter*{\listfigurename}%
%     \@mkboth{\MakeUppercase\listfigurename}{\MakeUppercase\listfigurename}%
%     \begingroup
%     \let\addvspace\@gobble
%     \def\l@figure{\xiao@figure}\parindent\z@
%     \let\contentsline\latexcontentsline
%     % 表头（用 tabular 实现）
%     \noindent
%     \centering
%     \hrule height 0.5pt  % 画横线
%     \zihao{5}
%     \linespread{1}
%     \begin{tabular}{|>{\centering}p{2cm}!{\vrule}>{\centering}p{\dimexpr\textwidth-6cm}!{\vrule}>{\centering}p{2cm}|@{}}
%         图序号 & 图名称 & 页码
%     \end{tabular}%
%     \hrule height 0.5pt  % 画横线
%     \@starttoc{lof}%
%     \endgroup
% }
%
% \def\xiao@figure#1{\xiao@figurei#1}
% \long\def\xiao@figurei\numberline#1#2#3{%
%     \noindent
%     \zihao{5}
%     \linespread{1}
%     \begin{tabular}{|>{\centering}p{2cm}!{\vrule}>{\centering}p{\dimexpr\textwidth-6cm}!{\vrule}>{\centering}p{2cm}|@{}}  
%         Fig.\ #1 & #2 & #3 
%     \end{tabular}%
%     \par
%     \hrule height 0.5pt  % 画横线
% }
%
% \let\contentsline\latexcontentsline

%---------------------------------------------------------------------------
%->> English Table of Contents Support
%---------------------------------------------------------------------------
\newcommand\engcontentsname{Contents}

%- 英文目录格式定义
%- 一级标题：Times New Roman小4号加粗，段前0.5行，段后0.5行，单倍行距
\newcommand*{\l@engchapter}[2]{%
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        \vspace{6pt}% 段前0.5行
        \setlength\@tempdima{1.5em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            \leavevmode \linespread{1.0}\selectfont\zihao{-4}\bfseries\rmfamily% Times New Roman小4号加粗，单倍行距
            \advance\leftskip\@tempdima
            \hskip -\leftskip
            #1\nobreak
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
            \vspace{6pt}% 段后0.5行
            \penalty\@highpenalty
        \endgroup
    \fi
}

%- 二级标题：Times New Roman小4号，行距固定值20磅
\newcommand*{\l@engsection}[2]{%
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        \setlength\@tempdima{1em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            \leavevmode \setlength{\baselineskip}{20pt}\zihao{-4}\rmfamily% Times New Roman小4号，行距固定值20磅
            \leftskip \@tempdima
            \advance\leftskip\@tempdima
            #1\nobreak
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
            \penalty\@highpenalty
        \endgroup
    \fi
}

%- 前置部分：Times New Roman小4号加粗，单倍行距，无段前段后
\newcommand*{\l@engfrontmatter}[2]{%
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        \setlength\@tempdima{1.5em}%
        \begingroup
            \parindent \z@ \rightskip \@pnumwidth
            \parfillskip -\@pnumwidth
            \leavevmode \linespread{1.0}\selectfont\zihao{-4}\bfseries\rmfamily% Times New Roman小4号加粗，单倍行距
            \advance\leftskip\@tempdima
            \hskip -\leftskip
            #1\nobreak
            \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
            \penalty\@highpenalty
        \endgroup
    \fi
}

\newcommand\tableofengcontents{%
    \if@twocolumn
      \@restonecoltrue\onecolumn
    \else
      \@restonecolfalse
    \fi
    \chapter*{\engcontentsname
        \@mkboth{%
           \MakeUppercase\engcontentsname}{\MakeUppercase\engcontentsname}}%
    % 在读取 toe 文件时，临时重定义格式命令
    \begingroup
        \let\l@chapter\l@engchapter
        \let\l@section\l@engsection
        \let\l@frontmatter\l@engfrontmatter
        \@starttoc{toe}%
    \endgroup
    \if@restonecol\twocolumn\fi
}

%- 在中文目录末尾添加手动条目（无页码）
%- 格式：黑体小4号，单倍行距，靠左对齐
\newcommand{\addtoctailentries}{%
    \par
    \vspace{12pt}
    \linespread{1.0}\selectfont\zihao{-4}\heiti
    \noindent 参考文献\par
    \noindent 附录\par % 若论文不含附录，请注释本行，并同步注释 Thesis.tex 中的 \appendix 与 \input{Tex/Appendix}
    \noindent 作者简历\par
    \noindent 致谢\par
    \noindent 学位论文数据集\par
}

%- 在英文目录末尾添加手动条目（无页码）
%- 格式：Times New Roman小4号加粗，单倍行距，靠左对齐
\newcommand{\addengtoctailentries}{%
    \par
    \vspace{12pt}
    \linespread{1.0}\selectfont\zihao{-4}\bfseries\rmfamily
    \noindent References\par
    \noindent Appendix\par % Comment out if no appendix is used
    \noindent Author's Resume\par
    \noindent Acknowledgements\par
    \noindent \sdust@label@en@datacollection\par
}

% Define commands for adding English titles to TOC and document
\newcommand\echapter[1]{%
    {\linespread{1.0}\zihao{-2}\bfseries\rmfamily\raggedright \thechapter\ #1}% 英文标题：Times New Roman小2加粗，单倍行距，左对齐
    \addcontentsline{toe}{chapter}{\protect\numberline{\thechapter}#1}% 添加到英文目录
}

% Bilingual section command: 中文标题和英文标题在同一行
\newcommand{\bisection}[2]{%
    \section[#1]{#1 （{\mdseries\rmfamily #2}\sffamily）}% 目录中只显示中文标题，正文中显示中英文标题
    \addcontentsline{toe}{section}{\protect\numberline{\thesection}#2}% 添加英文标题到英文目录
}

% Bilingual section command without TOC entry: 不添加到目录（中文和英文目录都不添加）
\newcommand{\bisectionstar}[2]{%
    \section*{#1 （{\mdseries\rmfamily #2}）}% 不添加到目录，正文中显示中英文标题
}

% Define commands for backward compatibility
\newcommand\esection[1]{%
    \addcontentsline{toe}{section}{\protect\numberline{\thesection}#1}% 只添加到英文目录，不显示在正文中
}
\newcommand\esubsection[1]{%
    \addcontentsline{toe}{subsection}{\protect\numberline{\thesubsection}#1}% 只添加到英文目录，不显示在正文中
}
\newcommand\esubsubsection[1]{%
    \addcontentsline{toe}{subsubsection}{\protect\numberline{\thesubsubsection}#1}% 只添加到英文目录，不显示在正文中
}

\endinput
