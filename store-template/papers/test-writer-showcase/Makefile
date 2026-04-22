# Canonical compile commands for a vault-resident paper.
#
# Assumes the paper lives at store/papers/<slug>/ and the shared LaTeX
# stack at store/papers/latex/{cls,preamble,bib,figures}/.
#
# The paper's main.tex uses path-in-argument for \documentclass,
# \input, and \bibliography -- so neither pdflatex nor bibtex needs
# TEXINPUTS or BIBINPUTS set. This Makefile is just a convenience
# wrapper; the following commands work identically when run by hand
# from this directory:
#
#      pdflatex main.tex
#      bibtex main
#      pdflatex main.tex
#      pdflatex main.tex
#
# Usage:   make            (full build)
#          make quick      (single pdflatex pass, no bib)
#          make clean      (remove aux artifacts)
#          make distclean  (aux + main.pdf)

MAIN       := main
TEX        := pdflatex -interaction=nonstopmode -halt-on-error
BIBTEX     := bibtex

.PHONY: all quick clean distclean

all: $(MAIN).pdf

$(MAIN).pdf: $(MAIN).tex
	$(TEX) $(MAIN).tex
	$(BIBTEX) $(MAIN)
	$(TEX) $(MAIN).tex
	$(TEX) $(MAIN).tex

quick:
	$(TEX) $(MAIN).tex

clean:
	rm -f $(MAIN).aux $(MAIN).log $(MAIN).out $(MAIN).bbl $(MAIN).blg \
	      $(MAIN).toc $(MAIN).lof $(MAIN).lot $(MAIN).synctex.gz

distclean: clean
	rm -f $(MAIN).pdf
