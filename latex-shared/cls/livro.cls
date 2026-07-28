\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{livro}[2026/07/28 Classe LaTeX compartilhada para os livros deste projeto]

% Opcoes passadas em \documentclass[...]{livro} (ex: 11pt) vao direto para "book"
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
\ProcessOptions\relax
\LoadClass[12pt,a4paper,oneside]{book}

% Pacotes basicos comuns a todos os livros
\RequirePackage[utf8]{inputenc}
\RequirePackage[T1]{fontenc}
\RequirePackage[portuguese]{babel} % Ajuste no main.tex do livro se ele for escrito em outro idioma
\RequirePackage{graphicx}
\RequirePackage{geometry}
\RequirePackage{cite}
\RequirePackage{lipsum} % Texto fake para rascunho; cada livro pode simplesmente nao usar \lipsum
\RequirePackage{hyperref}

% Margens padrao
\geometry{
    a4paper,
    total={170mm,257mm},
    left=20mm,
    top=20mm,
}

% Configuracao padrao do hyperref. Cada livro deve definir seu proprio
% pdftitle (e pdfauthor, se quiser) com \hypersetup no main.tex, depois do
% \documentclass.
\hypersetup{
    colorlinks=true,
    linkcolor=blue,
    filecolor=magenta,
    urlcolor=cyan,
    pdfpagemode=FullScreen,
}
