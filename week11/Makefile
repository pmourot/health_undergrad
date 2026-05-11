slides_sections_hospitals := $(shell grep '\\input' week11_hospitals.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')
slides_sections_doctors_nurses := $(shell grep '\\input' week11_doctors_nurses.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')

all: week11_hospitals.pdf week11_doctors_nurses.pdf

week11_hospitals.pdf: week11_hospitals.tex $(slides_sections_hospitals)
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

week11_doctors_nurses.pdf: week11_doctors_nurses.tex $(slides_sections_doctors_nurses)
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
