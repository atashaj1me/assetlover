\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{workingpaper}[2026/04/22 v0.1 Working-Paper shared base class]

% =====================================================================
%  WORKING-PAPER BASE CLASS
%  File: store/papers/latex/cls/workingpaper.cls
% ---------------------------------------------------------------------
%  Internal base class shared by ochna.cls (personal research brand)
%  and fulbright.cls (Fulbright University Vietnam).
%
%  Do NOT \documentclass{workingpaper} directly in a paper -- load a
%  brand class instead. This file exists solely to factor out the ~85%
%  of content that was duplicated across the two brand classes.
%
%  Vault layout this class is designed for:
%
%     store/papers/latex/cls/           this file + ochna.cls + fulbright.cls
%     store/papers/latex/bib/           master.bib and per-project subsets
%     store/papers/latex/figures/       shared figures
%     store/papers/latex/figures/logos/ brand logos (resolved via \graphicspath)
%     store/papers/latex/preamble/      reusable \input-able fragments
%     store/papers/<slug>/              per-paper main.tex
%
%  Rationale for colocating `latex/` inside `papers/`: keeps the
%  resource tree exactly one level above every main.tex, so relative
%  paths are short (`../latex/...`) and a bare `pdflatex main.tex`
%  (with no TEXINPUTS env) resolves everything via \input and
%  \documentclass path-in-argument.
%
%  Brand classes populate the masthead via the commands declared under
%  "Masthead machinery" below: \classification, \subject, \logofile,
%  \logoscale, \mastheadbottomskip.
% =====================================================================


% ---------------------------------------------------------------------
%  Class options
%
%  Recognized:
%    anonymous    strip author line (double-blind submission mode)
%    draft        passed through to article; hyperref turns links grey
%    final        passed through to article (default)
%    <other>      passed to article (a4paper, letterpaper, 10pt, ...)
% ---------------------------------------------------------------------
\newif\ifwp@anonymous   \wp@anonymousfalse

\DeclareOption{anonymous}{\wp@anonymoustrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ExecuteOptions{a4paper,11pt}
\ProcessOptions\relax

\LoadClass{article}


% ---------------------------------------------------------------------
%  Core packages
% ---------------------------------------------------------------------
\RequirePackage{graphicx}
\RequirePackage[dvipsnames]{xcolor}   % load early so later packages see colors

% Fonts and math.
%   cmbright    -- CM Bright Sans for body, title, article info
%   lmodern     -- Latin Modern Roman for section headlines
%   newtxmath   -- math font (includes AMS symbols; do NOT also load amssymb)
%
% Load order is deliberate: amsmath + amsthm MUST come before newtxmath,
% otherwise newtxmath eagerly defines \openbox and amsthm collides on its
% own \openbox definition ("LaTeX Error: Command \openbox already defined").
\RequirePackage{cmbright}
\RequirePackage{lmodern}
\RequirePackage{anyfontsize}
\RequirePackage{amsmath}
\RequirePackage{amsthm}               % proper theorem styles + built-in `proof`
\RequirePackage{newtxmath}
\RequirePackage{bm}

% Layout
\RequirePackage{fancyhdr}
\RequirePackage{geometry}
  \geometry{margin=0.8in}
\RequirePackage{parskip}
  \setlength{\parskip}{10pt}
  \setlength{\parindent}{20pt}
\RequirePackage{titlesec}

% Floats, lists, tables
\RequirePackage{pgfplots}
\RequirePackage{float}
\RequirePackage{enumitem}
\RequirePackage{dirtytalk}
\RequirePackage{booktabs}
\RequirePackage{tabularx}

% References
\RequirePackage{apacite}
\RequirePackage[toc,page]{appendix}

% ---------------------------------------------------------------------
%  Compatibility patch: apacite (2013, unmaintained) vs. hyperref
%  (2024+).
%
%  Symptom without this patch: the THIRD pdflatex pass -- once .aux
%  contains resolved \bibcite entries -- aborts with
%    "! Undefined control sequence. \hyper@@link -> ...".
%
%  Root cause: hyperref, at package-load time, checks
%  \@ifundefined{NAT@parse}. If undefined (i.e. natbib is not loaded),
%  hyperref installs its OWN \bibcite that emits \hyper@@link calls.
%  apacite tries to "fool" hyperref by defining \NAT@parse, but does
%  so in \AtBeginDocument -- which fires AFTER hyperref has already
%  taken over \bibcite. The hyperref-installed \bibcite builds a
%  \b@<key> macro whose body is \hyper@@link[...]{}{...}{...}; when
%  apacite later does \protected@edef on \csname b@<key>\endcsname,
%  the non-robust \hyper@@link expansion hits \Hy@reserved@a and
%  friends in an unexpandable context, and TeX gives up.
%
%  Fix: pre-define \NAT@parse BEFORE loading hyperref so the
%  bibcite-takeover branch is skipped entirely. apacite's own
%  \bibcite = \APACbibcite then remains in force, citations resolve
%  normally, and cite->bib anchors are wired up via apacite's
%  \hyper@natlinkstart / \hyper@natanchorstart hooks (which hyperref
%  supplies unconditionally).
%
%  Inside a .cls file, @-as-letter is already active, so no
%  \makeatletter / \makeatother wrapper is needed.
% ---------------------------------------------------------------------
\@ifundefined{NAT@parse}{%
  \def\NAT@parse{This is a fake natbib command to fool hyperref.}%
}{}

% hyperref must load after almost everything
\RequirePackage[colorlinks=true, allcolors=BlueViolet]{hyperref}


% ---------------------------------------------------------------------
%  Graphics search path
%
%  Resolves \includegraphics{foo.png} against, in order:
%    ./                         per-paper working dir (main.tex)
%    ./figures/                 per-paper figures subfolder
%    ./logo/                    legacy per-paper logo folder
%    ../latex/figures/          vault-shared figures
%    ../latex/figures/logos/    vault-shared brand logos
%
%  The last two assume the standard vault layout:
%      store/papers/<slug>/main.tex   and   store/papers/latex/figures/
% ---------------------------------------------------------------------
\graphicspath{%
  {./}%
  {./figures/}%
  {./logo/}%
  {../latex/figures/}%
  {../latex/figures/logos/}%
}


% ---------------------------------------------------------------------
%  Fonts: body in CM Sans (cmbright / cmss); section headings in Roman
%  (Latin Modern) via \rmfamily inside \titleformat.
%
%  Sequence is subtle: \titleformat captures \rmfamily as a token. When
%  sections are typeset, \rmfamily activates whatever \rmdefault is at
%  that moment, which we fix to lmr in the line below. Meanwhile body
%  text uses the cmbright/cmss family via \sfdefault.
% ---------------------------------------------------------------------
\renewcommand{\rmdefault}{cmss}   % initial override -- will be flipped again
\renewcommand{\sfdefault}{cmss}   % body text family (CM Sans)


% ---------------------------------------------------------------------
%  Section heading sizes -- brand classes can override via
%  \renewcommand of the three \wp@*size macros below. The values are
%  looked up lazily at typeset time, so a brand class only needs to
%  renew the macros (no re-\titleformat required).
% ---------------------------------------------------------------------
\providecommand{\wp@sectionsize}     {\fontsize{13pt}{16pt}}
\providecommand{\wp@subsectionsize}  {\fontsize{12pt}{15pt}}
\providecommand{\wp@subsubsectionsize}{\fontsize{12pt}{14pt}}

\titleformat{\section}
  {\normalfont\wp@sectionsize\bfseries\rmfamily}{\thesection}{1em}{}
\titleformat{\subsection}
  {\normalfont\wp@subsectionsize\bfseries\rmfamily}{\thesubsection}{1em}{}
\titleformat{\subsubsection}
  {\normalfont\wp@subsubsectionsize\bfseries\rmfamily}{\thesubsubsection}{1em}{}

% Now flip \rmdefault so section headings -- and only they, via \rmfamily
% -- render in Latin Modern Roman.
\renewcommand{\rmdefault}{lmr}


% ---------------------------------------------------------------------
%  Math operators
%
%  Kept in-class for backward compatibility. If the list grows, migrate
%  to store/latex/preamble/math-operators.tex and \input from main.tex.
% ---------------------------------------------------------------------
\DeclareMathOperator*{\argmax}{arg\,max}
\DeclareMathOperator*{\argmin}{arg\,min}
\DeclareMathOperator*{\plim}{plim}


% ---------------------------------------------------------------------
%  Theorem environments (AMS-styled, section-scoped numbering)
%
%  Three style families:
%    plain       -- theorem, proposition, lemma, corollary  (italic body)
%    definition  -- definition, model, example              (roman body)
%    remark      -- remark, assumption                      (roman body, italic head)
%
%  The `proof` environment comes from amsthm; do NOT \newtheorem it.
% ---------------------------------------------------------------------
\theoremstyle{plain}
\newtheorem{theorem}{Theorem}[section]
\newtheorem{proposition}{Proposition}[section]
\newtheorem{lemma}{Lemma}[section]
\newtheorem{corollary}{Corollary}[section]

\theoremstyle{definition}
\newtheorem{definition}{Definition}[section]
\newtheorem{model}{Model}[section]
\newtheorem{example}{Example}[section]

\theoremstyle{remark}
\newtheorem{remark}{Remark}[section]
\newtheorem{assumption}{Assumption}[section]


% ---------------------------------------------------------------------
%  Abstract -- compact, left-flush, inline "Abstract" label
% ---------------------------------------------------------------------
\renewenvironment{abstract}
  {\noindent\fontsize{10pt}{12pt}\selectfont\textbf{Abstract\quad}\ignorespaces}
  {\par}


% ---------------------------------------------------------------------
%  Bibliography defaults
% ---------------------------------------------------------------------
\renewcommand{\refname}{References}
\bibliographystyle{apacite}


% ---------------------------------------------------------------------
%  Masthead machinery
%
%  Brand classes populate these via the public commands below.
%  Defaults are empty/placeholder; \maketitle skips empty slots.
% ---------------------------------------------------------------------
\newcommand{\wp@classification}{}
\newcommand{\wp@subject}{}
\newcommand{\wp@logofile}{}
\newcommand{\wp@logoscale}{1}
\newcommand{\wp@mastheadbottomskip}{-5pt}

\newcommand{\classification}[1]{\renewcommand{\wp@classification}{#1}}
\newcommand{\subject}[1]{\renewcommand{\wp@subject}{#1}}
\newcommand{\logofile}[1]{\renewcommand{\wp@logofile}{#1}}
\newcommand{\logoscale}[1]{\renewcommand{\wp@logoscale}{#1}}
\newcommand{\mastheadbottomskip}[1]{\renewcommand{\wp@mastheadbottomskip}{#1}}


% ---------------------------------------------------------------------
%  \maketitle
%
%  Two-column masthead:
%    left    brand logo (if \logofile was set)
%    right   classification / subject / date (each line suppressed if empty)
%  followed by title, author (or "withheld" in anonymous mode), and space.
% ---------------------------------------------------------------------
\renewcommand{\maketitle}{%
  \begin{flushleft}%
    \begin{minipage}{0.5\textwidth}%
      \ifx\wp@logofile\@empty\else
        \includegraphics[scale=\wp@logoscale]{\wp@logofile}%
      \fi
    \end{minipage}%
    \begin{minipage}{0.5\textwidth}%
      \raggedleft\scriptsize
      \ifx\wp@classification\@empty\else
        \vspace{-1pt}\wp@classification\\%
      \fi
      \ifx\wp@subject\@empty\else
        \vspace{-1pt}\wp@subject\\%
      \fi
      \vspace{-1pt}\@date
    \end{minipage}%
    \vspace{\wp@mastheadbottomskip}
    \vspace{5pt}

    {\Large\@title\par}%
    \vspace{10pt}%
    \ifwp@anonymous
      {\normalsize\textit{Author(s) withheld for blind review}\par}%
    \else
      {\normalsize\@author\par}%
    \fi
    \vspace{5pt}%
  \end{flushleft}%
  \vspace{5pt}%
}


% ---------------------------------------------------------------------
%  Document-start hooks
%    - fix 11pt body with 14pt leading (brand classes may override)
%    - wire \@title / \@author into PDF metadata
% ---------------------------------------------------------------------
\AtBeginDocument{%
  \fontsize{11pt}{14pt}\selectfont
  \hypersetup{%
    pdftitle={\@title},%
    pdfauthor={\ifwp@anonymous Anonymous\else\@author\fi}%
  }%
}


\endinput
