slides_sections_pharma := $(shell grep '\\input' week13_pharma.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')
slides_sections_antitrust := $(shell grep '\\input' week13_antitrust.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')

all: week13_pharma.pdf week13_antitrust.pdf

week13_pharma.pdf: week13_pharma.tex $(slides_sections_pharma)
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

week13_antitrust.pdf: week13_antitrust.tex $(slides_sections_antitrust)
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

#INPUT RECIPES
input/:
	mkdir $@

../tasks/%:
	$(MAKE) -C $(subst output/,code/,$(dir $@)) ../output/$(notdir $@)
