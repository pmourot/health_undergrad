
all: TFU_bank.pdf problem_set1_solutions.pdf problem_set1.pdf problem_set2_solutions.pdf problem_set2.pdf \
	midterm1_solutions.pdf midterm1.pdf midterm2_solution.pdf midterm2.pdf problem_set3_solutions.pdf problem_set3.pdf problem_set4_solutions.pdf problem_set4.pdf \
	problem_set5_optional.pdf problem_set5_optional_solutions.pdf problem_set7_optional.pdf problem_set7_optional_solutions.pdf \
	problem_set6.pdf problem_set6_solutions.pdf \
	final.pdf final_solutions.pdf

#TFU bank of questions with solutions
TFU_bank.pdf: TFU_bank.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)


#PS1
problem_set1.pdf: problem_set1.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

problem_set1_solutions.tex: problem_set1.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set1_solutions.pdf: problem_set1_solutions.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

#PS2
problem_set2.pdf: problem_set2.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

problem_set2_solutions.tex: problem_set2.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set2_solutions.pdf: problem_set2_solutions.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

#PS3
problem_set3.pdf: problem_set3.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

problem_set3_solutions.tex: problem_set3.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set3_solutions.pdf: problem_set3_solutions.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

#PS4
problem_set4.pdf: problem_set4.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

problem_set4_solutions.tex: problem_set4.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set4_solutions.pdf: problem_set4_solutions.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

#PS5 (optional)
problem_set5_optional.pdf: problem_set5_optional.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

problem_set5_optional_solutions.tex: problem_set5_optional.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set5_optional_solutions.pdf: problem_set5_optional_solutions.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

#PS7 (optional)
problem_set7_optional.pdf: problem_set7_optional.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

problem_set7_optional_solutions.tex: problem_set7_optional.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set7_optional_solutions.pdf: problem_set7_optional_solutions.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

#PS6
problem_set6.pdf: problem_set6.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

problem_set6_solutions.tex: problem_set6.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

problem_set6_solutions.pdf: problem_set6_solutions.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

#MIDTERM 1
midterm1.pdf: midterm1.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

midterm1_solutions.tex: midterm1.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

midterm1_solutions.pdf: midterm1_solutions.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm $(addprefix $(basename $<),.log .aux .out .toc)
	rm $(addprefix $(basename $<),.snm .nav)
	rm $(addprefix $(basename $<),.blg .bbl)

#MIDTERM 2
midterm2.pdf: midterm2.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

midterm2_solution.tex: midterm2.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

midterm2_solution.pdf: midterm2_solution.tex
	pdflatex $< 
	pdflatex $< 
	pdflatex $< 
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

#FINAL
final.pdf: final.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

final_solutions.tex: final.tex
	cat $< | sed 's/togglefalse{solutions}/toggletrue{solutions}/' > $@

final_solutions.pdf: final_solutions.tex
	pdflatex $<
	pdflatex $<
	pdflatex $<
	rm -f $(addprefix $(basename $<),.log .aux .out .toc)
	rm -f $(addprefix $(basename $<),.snm .nav)
	rm -f $(addprefix $(basename $<),.blg .bbl)

#INPUT RECIPES
input/:
	mkdir $@

../tasks/%: #Generic recipe to produce outputs from upstream tasks
	$(MAKE) -C $(subst output/,code/,$(dir $@)) ../output/$(notdir $@)
