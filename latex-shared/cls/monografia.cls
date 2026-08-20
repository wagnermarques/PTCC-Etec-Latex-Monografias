% monografia.cls
%
% Classe compartilhada por todas as monografias (TCC) deste repositorio.
% E uma fina camada de configuracao sobre o abnTeX2 (classe abntex2 +
% pacote abntex2cite), ajustando apenas os pontos em que o "Manual de
% Trabalho de Conclusao de Curso (TCC) nas Etecs" (CPS, 2a ed., 2022 --
% ver documentacao/referencias/) pede um numero especifico e diferente do
% padrao do abnTeX2 (fonte, tamanhos da capa/folha de rosto, margens).
% Tudo o que o abnTeX2 ja faz de acordo com a ABNT (espacamento 1,5,
% citacao longa recuada, numeracao de pagina comecando so na Introducao,
% resumo, sumario, referencias, apendices/anexos etc.) foi deixado como
% esta -- ver documentacao/referencias/abntex2.pdf para a lista completa
% de macros e ambientes disponiveis.
%
% Uso, a partir de monografias/<aluno>/main.tex:
%   \documentclass{../../latex-shared/cls/monografia}

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{monografia}[2026/08/20 v1.0 Monografia ABNT/CPS baseada em abnTeX2]

% --- Classe base -----------------------------------------------------
% Manual, 3.1.3: papel A4, "em uma so face da folha" (oneside).
% chapter=TITLE: titulos de secao primaria em CAIXA ALTA (Manual, 3.1.10).
% openany: com oneside, evita paginas em branco forcadas entre secoes.
% "english" habilita a hifenizacao correta do resumo em lingua
% estrangeira (Manual, 3.1.1.6) via \begin{otherlanguage*}{english}...
% no main.tex; "brazil" por ultimo mantem o portugues como idioma
% padrao do documento (ver abntex2.pdf, subsecao 4.8.1).
\LoadClass[
  12pt,
  oneside,
  openany,
  a4paper,
  chapter=TITLE,
  english,
  brazil
]{abntex2}

% --- Codificacao ------------------------------------------------------
% O abnTeX2 nao inclui esses pacotes automaticamente quando o documento e
% compilado com pdflatex (unico engine usado neste repositorio -- ver
% containers/Dockerfile e containers/Dockerfile.overleaf).
\RequirePackage[utf8]{inputenc}
\RequirePackage[T1]{fontenc}

% --- Citacoes: sistema autor-data ------------------------------------
% Manual, 3.1.15: "O CPS definiu a utilizacao do sistema autor-data para
% os trabalhos academicos da Instituicao." A opcao "alf" do abntex2cite
% e exatamente esse sistema (alfabetico/autor-data), em oposicao a "num".
\RequirePackage[alf]{abntex2cite}

% --- Margens ----------------------------------------------------------
% Manual, 3.1.3: "margem de 3cm a esquerda e na parte superior, e de 2cm
% a direita e na parte inferior".
\setlrmarginsandblock{3cm}{2cm}{*}
\setulmarginsandblock{3cm}{2cm}{*}
\checkandfixthelayout

% --- Fonte do documento -----------------------------------------------
% Manual, 3.1.3: "fonte Arial ou Calibri, tamanho 12 para o texto".
% TeX Gyre Heros e um clone metrico de Arial/Helvetica (mesma escolha
% ja usada por latex-shared/cls/livro.cls neste repositorio).
\RequirePackage{tgheros}
\renewcommand{\familydefault}{\sfdefault}
% \ABNTEXfontereduzida (citacao longa, notas de rodape, paginacao,
% legendas -- Manual, 3.1.3) ja e \footnotesize, que em 12pt equivale a
% 10pt: nada a fazer aqui.

% --- Espacamento entre paragrafos --------------------------------------
% Manual, 3.1.3: "antes 0pt e depois 6pt". O abnTeX2/memoir controla o
% espaco entre paragrafos com um unico comprimento (\parskip), que
% produz visualmente o mesmo resultado de um "depois: 6pt" do Word.
\setlength{\parskip}{6pt}
% Espacamento entre linhas (1,5 no corpo; simples em citacao longa, nota
% de rodape, legendas e resumo -- Manual, 3.1.4) e a contagem/impressao
% de pagina (numerada so a partir da Introducao -- Manual, 3.1.9) ja sao
% o comportamento padrao do abnTeX2: nada a fazer aqui.

% --- Capa e folha de rosto: fonte Arial 14 ----------------------------
% Manual, 3.1.1.1 e 3.1.1.2: todos os campos da capa e da folha de rosto
% em "Fonte Arial 14", com o titulo em negrito caixa alta. O abnTeX2 usa
% por padrao \Large/\Huge (tamanhos relativos, nao literalmente 14pt);
% aqui fixamos o tamanho literal pedido pelo Manual.
\newcommand{\monografiafontecapa}{\fontsize{14}{16.8}\selectfont}

% Da aqui ate o \makeatother final: usa macros internas do abnTeX2 (com
% @ no nome, ex. \abntex@ifnotempty), por isso tudo fica dentro de um
% unico bloco \makeatletter/\makeatother.
\makeatletter

\renewcommand{\imprimircapa}{%
  \begin{capa}%
    \center
    \ABNTEXchapterfont\monografiafontecapa\bfseries
    \imprimirinstituicao

    \vspace*{1cm}

    {\ABNTEXchapterfont\monografiafontecapa\bfseries\imprimirautor}

    \vfill
    \begin{center}
      \ABNTEXchapterfont\monografiafontecapa\bfseries\MakeUppercase{\imprimirtitulo}
    \end{center}
    \vfill

    {\ABNTEXchapterfont\monografiafontecapa\imprimirlocal}

    {\ABNTEXchapterfont\monografiafontecapa\imprimirdata}

    \vspace*{1cm}
  \end{capa}
}

% Nota: NAO usamos \renewcommand{\folhaderostocontent} + \imprimirfolhaderosto
% aqui. \imprimirfolhaderosto (abntex2.cls) delega para
% \imprimirfolhaderostonostar, que escreve `\begin{folhaderosto}{#1}` -- um
% grupo extra `{#1}` que nao e consumido como argumento do ambiente (ele so
% aceita `[...]`) e sobra como token solto, quebrando o balanceamento de
% chaves e empurrando o conteudo para a pagina errada. Por isso chamamos o
% ambiente `folhaderosto` diretamente, do mesmo jeito que
% \imprimirfolhadeaprovacaopadrao chama `folhadeaprovacao` abaixo.
\newcommand{\imprimirfolhaderostopadrao}{%
  \begin{folhaderosto}
    \begin{center}
      {\ABNTEXchapterfont\monografiafontecapa\bfseries\imprimirautor}

      \vspace*{\fill}\vspace*{\fill}
      \begin{center}
        \ABNTEXchapterfont\monografiafontecapa\bfseries\MakeUppercase{\imprimirtitulo}
      \end{center}
      \vspace*{\fill}

      % Manual, 3.1.1.2(d): nota explicativa em Arial 11, espacamento
      % simples, alinhada a partir do centro da pagina para a direita.
      \abntex@ifnotempty{\imprimirpreambulo}{%
        \hspace{.45\textwidth}
        \begin{minipage}{.5\textwidth}
          \fontsize{11}{13}\selectfont
          \SingleSpacing
          \imprimirpreambulo
        \end{minipage}%
        \vspace*{\fill}
      }%

      {\abntex@ifnotempty{\imprimirinstituicao}{\ABNTEXchapterfont\monografiafontecapa\imprimirinstituicao\vspace*{\fill}}}

      % Manual, 3.1.1.2(e): nome do professor do componente curricular de TCC.
      {\monografiafontecapa\imprimirorientadorRotulo~\imprimirorientador\par}
      \abntex@ifnotempty{\imprimircoorientador}{%
        {\monografiafontecapa\imprimircoorientadorRotulo~\imprimircoorientador}%
      }%
      \vspace*{\fill}

      {\monografiafontecapa\imprimirlocal}
      \par
      {\monografiafontecapa\imprimirdata}
      \vspace*{1cm}
    \end{center}
  \end{folhaderosto}
}

% --- Folha de aprovacao: modelo padrao para banca de TCC de Etec -----
% Manual, 3.1.1 (tabela) marca a folha de aprovacao como obrigatoria,
% mas nao define um layout fixo (varia por Etec/curso). Este modelo
% segue o padrao do abnTeX2 (ver documentacao/referencias/abntex2.pdf,
% 5.5), com uma banca de orientador + 2 avaliadores, comum em TCCs de
% Etec. Ajuste no main.tex do aluno se a banca da sua Etec for diferente.
\newcommand{\imprimirfolhadeaprovacaopadrao}{%
  \begin{folhadeaprovacao}
    \begin{center}
      {\ABNTEXchapterfont\monografiafontecapa\bfseries\imprimirautor}

      \vspace*{\fill}\vspace*{\fill}
      \begin{center}
        \ABNTEXchapterfont\monografiafontecapa\bfseries\MakeUppercase{\imprimirtitulo}
      \end{center}
      \vspace*{\fill}

      \abntex@ifnotempty{\imprimirpreambulo}{%
        \hspace{.45\textwidth}
        \begin{minipage}{.5\textwidth}
          \fontsize{11}{13}\selectfont
          \SingleSpacing
          \imprimirpreambulo
        \end{minipage}%
        \vspace*{\fill}
      }%
    \end{center}

    Trabalho aprovado. \imprimirlocal, \imprimirdata:

    \assinatura{\textbf{\imprimirorientador} \\ \imprimirorientadorRotulo}
    \assinatura{\textbf{Professor(a)} \\ Avaliador(a) 1}
    \assinatura{\textbf{Professor(a)} \\ Avaliador(a) 2}
  \end{folhadeaprovacao}
}

\makeatother

\endinput
