\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{livro}[2026/07/30 Classe LaTeX compartilhada -- formato copiado do livro CDeP3/Unesp (edicao digital)]

% ---------------------------------------------------------------------------
% Este formato reproduz, em pdfLaTeX, o visual da edicao DIGITAL do livro de
% referencia diagramado no Adobe InDesign (LIVRO24-EFD, Cultura Academica).
% Nao ha .cls original para copiar: o layout abaixo foi medido pagina a pagina
% (mancha de texto, entrelinha, fontes) e reconstruido em camadas. Cada camada
% esta comentada e pode ser ajustada de forma independente. Veja o inventario
% em documentacao/formato-livro.org.
%
% Toda a configuracao usa apenas pacotes presentes no esquema *full* do
% TeX Live (imagem texlive e espelho Overleaf), sem trocar o engine: continua
% pdfLaTeX (`latexmk -pdf`), compilando igual localmente e no container.
% ---------------------------------------------------------------------------

% Opcoes passadas em \documentclass[...]{livro} (ex: 12pt) vao direto para "book"
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
\ProcessOptions\relax
% 11pt e oneside reproduzem a edicao digital (pagina unica, sem espelhamento).
\LoadClass[11pt,oneside]{book}

% Pacotes basicos comuns a todos os livros
\RequirePackage[utf8]{inputenc}
\RequirePackage[T1]{fontenc}
\RequirePackage[portuguese]{babel} % Ajuste no main.tex se o livro for em outro idioma
\RequirePackage{graphicx}
\RequirePackage{geometry}
\RequirePackage{setspace}
\RequirePackage{indentfirst}        % recua tambem o 1o paragrafo apos titulos (como na referencia)
\RequirePackage{microtype}          % justificacao mais limpa, como no InDesign
\RequirePackage[svgnames]{xcolor}
\RequirePackage{titlesec}
\RequirePackage{titletoc}
\RequirePackage{fancyhdr}
\RequirePackage{cite}
\RequirePackage{lipsum}             % texto fake para rascunho; use ou nao

% ===========================================================================
% CAMADA 1 -- GEOMETRIA DA PAGINA (mancha medida no PDF de referencia)
% Formato de miolo: 210 x 280 mm (NAO e A4). Margens L/R = 12,7 mm (0,5"),
% mancha de 184,6 mm de largura, corpo comecando a 22,9 mm do topo. O
% cabecalho fica junto ao topo (~3,4 mm) e o folio, centralizado no rodape.
% ===========================================================================
\geometry{
    paperwidth=210mm,
    paperheight=280mm,
    left=12.7mm,
    right=12.7mm,
    top=22.9mm,
    bottom=19.2mm,
    headheight=14pt,
    headsep=13mm,
    footskip=11mm,
}

% ===========================================================================
% CAMADA 2 -- FONTES
% Corpo em TeX Gyre Heros (clone metrico de Helvetica/Arial, que e a fonte do
% texto na referencia). Titulos em Lato (a fonte dos titulos na referencia),
% disponivel no TeX Live full / Overleaf. Se a Lato nao existir (ex.: TeX Live
% de distro enxuto), cai para a sans em negrito, sem quebrar a compilacao.
% ===========================================================================
% ATENCAO: o lato.sty so mexe em \sfdefault se for carregado com a opcao
% "defaultsans"; carregado sem opcao, ele apenas EXPOE a familia em
% \latofamily e deixa \sfdefault como estava. Por isso pegamos a familia
% direto de \latofamily -- ler \sfdefault aqui devolveria "cmss" (a sans do
% Computer Modern), e os titulos sairiam todos na fonte errada.
\IfFileExists{lato.sty}{%
    \RequirePackage{lato}%                 expoe a familia Lato em \latofamily
    \edef\headingfamily{\latofamily}%      congela a familia Lato para os titulos
    \RequirePackage{tgheros}%              tgheros assume \sfdefault (corpo)
    \renewcommand*\familydefault{\sfdefault}%
    \newcommand{\headingfont}{\fontfamily{\headingfamily}\fontseries{\bfdefault}\selectfont}%
}{%
    \RequirePackage{tgheros}%
    \renewcommand*\familydefault{\sfdefault}%
    \newcommand{\headingfont}{\sffamily\bfseries}%
}

% ===========================================================================
% CAMADA 3 -- CORPO DE TEXTO
% Texto justificado (padrao do book), recuo de primeira linha ~1,25 cm e
% entrelinha folgada (passo de ~18 pt sobre corpo 11 pt), como na referencia.
% ===========================================================================
\setstretch{1.30}
\setlength{\parindent}{1.25cm}
\setlength{\parskip}{0pt}

% ===========================================================================
% CAMADA 4 -- TITULOS (titlesec)
% Titulos de capitulo centralizados, em CAIXA ALTA, Lato, grandes -- como
% APRESENTACAO / PREFACIO / SUMARIO na referencia. \chapter* (frontmatter)
% sai sem numero; \chapter numerado exibe o numero antes do titulo.
% ===========================================================================
\titleformat{\chapter}[hang]
    {\headingfont\centering\fontsize{18}{22}\selectfont}
    {\thechapter\quad}{0pt}{\MakeUppercase}
\titlespacing*{\chapter}{0pt}{0pt}{20pt}

\titleformat{\section}
    {\headingfont\fontsize{13}{16}\selectfont}
    {\thesection}{0.6em}{}
\titlespacing*{\section}{0pt}{1.5\baselineskip}{0.6\baselineskip}

\titleformat{\subsection}
    {\headingfont\fontsize{11.5}{14}\selectfont}
    {\thesubsection}{0.6em}{}
\titlespacing*{\subsection}{0pt}{1\baselineskip}{0.4\baselineskip}

% ===========================================================================
% CAMADA 5 -- CABECALHO E RODAPE (fancyhdr)
% Cabecalho: titulo do livro centralizado, em CAIXA ALTA, Lato, cinza, corpo
% pequeno. Rodape: folio (numero de pagina) centralizado. Sem filetes.
% O titulo do cabecalho vem de \setrunningtitle{...}; se nao for definido,
% usa \title{...} automaticamente. A pagestyle "plain" (aberturas de capitulo)
% recebe o mesmo cabecalho/rodape para manter o correr na referencia.
% ===========================================================================
\def\runningtitle{}
\newcommand{\setrunningtitle}[1]{\def\runningtitle{#1}}
\AtBeginDocument{%
    \ifx\runningtitle\@empty
        \expandafter\gdef\expandafter\runningtitle\expandafter{\@title}%
    \fi
}
\newcommand{\livro@header}{\headingfont\footnotesize\color{gray!70!black}%
    \MakeUppercase{\runningtitle}}
\newcommand{\livro@footer}{\normalfont\small\thepage}

\pagestyle{fancy}
\fancyhf{}
\fancyhead[C]{\livro@header}
\fancyfoot[C]{\livro@footer}
\renewcommand{\headrulewidth}{0pt}
\renewcommand{\footrulewidth}{0pt}

\fancypagestyle{plain}{%
    \fancyhf{}%
    \fancyhead[C]{\livro@header}%
    \fancyfoot[C]{\livro@footer}%
    \renewcommand{\headrulewidth}{0pt}%
    \renewcommand{\footrulewidth}{0pt}%
}

% ===========================================================================
% CAMADA 6 -- SUMARIO (titletoc)
% Titulo "SUMARIO" (via \contentsname do babel-pt, formatado pela Camada 4),
% entradas de capitulo com preenchimento pontilhado ate o folio; entradas de
% secao recuadas. Os links azuis vem do hyperref (colorlinks) abaixo.
% ===========================================================================
% babel-portuguese redefine \contentsname em \begin{document}; por isso o
% "Sumario" precisa ir no hook de legendas do babel para vencer (senao sai
% "Conteudo"). O titulo e posto em CAIXA ALTA pela Camada 4 -> "SUMARIO".
\addto\captionsportuguese{\renewcommand{\contentsname}{Sum\'ario}}
\contentsmargin{2.5em}
\titlecontents{chapter}[0pt]
    {\addvspace{10pt}\headingfont\normalsize}
    {\contentslabel{1.6em}}{}
    {\titlerule*[0.6pc]{.}\contentspage}[\vspace{2pt}]
\titlecontents{section}[2.2em]
    {\footnotesize}
    {\contentslabel{2.2em}}{}
    {\titlerule*[0.6pc]{.}\contentspage}

% ===========================================================================
% HYPERREF -- carregado por ultimo (recomendado). Links coloridos como na
% referencia (sumario/citacoes em azul). Cada livro pode redefinir pdftitle
% e pdfauthor no main.tex com \hypersetup depois do \documentclass.
% ===========================================================================
\RequirePackage{hyperref}
\hypersetup{
    colorlinks=true,
    linkcolor=blue,
    citecolor=blue,
    filecolor=magenta,
    urlcolor=cyan,
    pdfpagemode=UseOutlines,
}
