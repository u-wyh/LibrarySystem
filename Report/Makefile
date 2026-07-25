LATEX ?= xelatex
BIBTEX ?= bibtex
MAIN ?= main
PDF := $(MAIN).pdf

AUX_FILES := $(MAIN).aux $(MAIN).log $(MAIN).out $(MAIN).toc $(MAIN).lof $(MAIN).lot $(MAIN).bbl $(MAIN).blg

.PHONY: all build clean distclean

all: build

build: $(PDF)

$(PDF): $(MAIN).tex SHUreport.sty figures/* reference.bib
	$(LATEX) -interaction=nonstopmode -file-line-error $(MAIN).tex
	@if [ -s $(MAIN).aux ] && grep -q '\\bibdata' $(MAIN).aux; then \
		$(BIBTEX) $(MAIN) || true; \
	fi
	$(LATEX) -interaction=nonstopmode -file-line-error $(MAIN).tex
	$(LATEX) -interaction=nonstopmode -file-line-error $(MAIN).tex

clean:
	rm -f $(AUX_FILES)

distclean: clean
	rm -f $(PDF)
