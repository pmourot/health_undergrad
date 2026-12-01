slides_sections_provider_payments := $(shell grep '\\input' week12_provider_payments.tex | grep -v '%.*input' | grep -o 'sections/[A-Za-z0-9_\-]*\.tex')

all: week12_provider_payments.pdf

week12_provider_payments.pdf: week12_provider_payments.tex $(slides_sections_provider_payments)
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
