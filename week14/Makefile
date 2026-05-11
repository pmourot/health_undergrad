slides_sections_geographic_variationI := $(shell grep '\\input' week14_geographic_variationI.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')
slides_sections_geographic_variationII := $(shell grep '\\input' week14_geographic_variationII.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')
slides_sections_gradesummary := $(shell grep '\\input' week14_gradesummary.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')

all: week14_geographic_variationI.pdf week14_geographic_variationII.pdf week14_gradesummary.pdf

week14_geographic_variationI.pdf: week14_geographic_variationI.tex $(slides_sections_geographic_variationI)
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

week14_geographic_variationII.pdf: week14_geographic_variationII.tex $(slides_sections_geographic_variationII)
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

week14_gradesummary.pdf: week14_gradesummary.tex $(slides_sections_gradesummary)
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
