# Makefile for computational-physics-handouts 12/25/26
# (c) 2026 Donald Candela - Licensed under
# CC BY 4.0 (creativecommons.org/licences/by/4.0)

# make 101: This Makefile is more or less as recommended by GenAI
# 12/17-24/26, but I have added comments explaining how things work.

# This Makefile is used to process several types of source file into
# postable files, for the purpose of maintaining a set of handouts.
# Specifically
# (a) jupyter nbconvert is applied to Jupyter Notebook (.ipynb) files to
# give postable HTML (.html) files with embedded images, so no separate
# _files directories should be needed.
# (b) soffice (command-line LibreOffice) is applied to MS Word (.docx),
# MS PowerPoint (.pptx), and LibreOffice Impress (.odp) files to give
# postable PDF (.pdf) files.
# (c) latexmk (Latex build driver, runs multiple passes and bibtex) is
# applied to Latex (.tex) files to give postable PDF (.pdf) files.

# NOTES:
# 1. Before running make with this Makefile, the source materials must be
# put into subdirectories as follows.  Any of these subdirectories can be
# empty or missing if there are no postable documents of the corresponding
# type to be made:
#    (a) JN (.ipynb) files should be put in src/ipnynbs/ and any figures
#    loaded by the JNs should be put in src/jn_figs/.  Within the JNs the
#    figures can be plotted with the following markdown in a text cell:
#        ![alternative figure text](../jn_figs/fig1.png)
#    It assumed that all such figure files are .png's (in the pattern for
#    making .html files below.
#    (b) MS Word (.docx) files should be put in src/docxs/
#    (c) MS Powerpoint (.pptx) files should be put in src/pptxs/
#    (d) LiberOffice Impress (.odp) files should be put in src/odps/
#    (e) Latex source (.tex) and bibliography (.bib) files should be put
#    in src/latex/ and figure files loaded by the .tex files should be put
#    in src/latex_figs/.  Within the .tex files the figures can be 
#    referenced like ../latex_figs/fig2.png.  It is assumed that all
#    such figure files are .png's (in the definition of TEK_DEPS below).
# 2. The source files (.ipynb, .docx, .pptx, .odp, .tex, .bib., .png)
# must NOT HAVE SPACES in their filenames - spaces would confound the
# wildcard expansion used below.
# 3. The conversion programs (jupyter nbconvert, soffice, latexmk) must
# be locally installed (check with "soffice --version", install with
# "sudo apt install ..."). Similarly document classes and packages used
# by .tex source programs must be locally installed.
# 4. Running:
#    make         # make all targets newer than their sources (normal
#                 # usage after editing sources)
#    make -n      # do a dry run without touching any files, always run
#                 # after editing Makefile.
#    make -B      # force a full rebuild of all target files from sources

# Set where files to be posted will go. If Github Pages will be used to
# post the files this must be docs.
POST := docs

# These commands use the $(wildcard <pattern>) function to construct
# space-separated lists of all source files matching the supplied patterns,
# for Jupyter Notebook (.ipynb), MS word (.docx), Powerpoint slide (.pptx),
# LibreOffice Impress slide (.odp), and Latex (.tex) files.
IPYNBS := $(wildcard src/ipynbs/*.ipynb)
DOCXS := $(wildcard src/docxs/*.docx)
PPTXS := $(wildcard src/pptxs/*.pptx)
ODPS := $(wildcard src/odps/*.odp)
TEXS := $(wildcard src/texs/*.tex)
TEX_DEPS := $(wildcard src/latex/*.bib) $(wildcard src/latex_figs/*.png)

# Check for source filenames with spaces, which otherwise give
# mysterious error messages.  (Could expand this to check for spaces
# in .png and .bib filenames, not done here.)
ifneq ($(filter-out %.ipynb,$(IPYNBS)),)
  $(error Error: Filename with spaces in src/ipynbs/)
endif
ifneq ($(filter-out %.docx,$(DOCXS)),)
  $(error Error: Filename with spaces in src/docxs/)
endif
ifneq ($(filter-out %.pptx,$(PPTXS)),)
  $(error Error: Filename with spaces in src/pptxs/)
endif
ifneq ($(filter-out %.odp,$(ODPS)),)
  $(error Error: Filename with spaces in src/odps/)
endif
ifneq ($(filter-out %.tex,$(TEXS)),)
  $(error Error: Filename with spaces in src/texs/)
endif

# These commands use the $(patsubst <pattern>,<replacement>,<list>)
# function along with the source-file lists made above to make lists
# of all the needed HTML and PDF output files.
HTML_OUT := $(patsubst src/ipynbs/%.ipynb,$(POST)/%.html,$(IPYNBS))
PDF_OUT := $(patsubst src/docxs/%.docx,$(POST)/%.pdf,$(DOCXS)) \
           $(patsubst src/pptxs/%.pptx,$(POST)/%.pdf,$(PPTXS)) \
           $(patsubst src/odps/%.odp,$(POST)/%.pdf,$(ODPS)) \
           $(patsubst src/texs/%.tex,$(POST)/%.pdf,$(TEXS))

# .PHONY is a special target used to list commands that must be done
# rather than files that must be made.
.PHONY: all html pdf clean checksums

# all is the first target (as is conventional) and will be done if "make"
# or "make all" is executed.  It causes the needed html and pdf files to
# be made.
all: html pdf
html: $(HTML_OUT)
pdf: $(PDF_OUT)

# Next are the pattern rules followed by tab-indented recipes for
# satisfying the patterns.  Notes (make 101):
# 1. On the PATTERN LINES % is a wildcard. The all command above has
# already created lists of .html and .pdf files to be made, and these
# will match the pattern in the target (item before the :) in the rules
# below. Due to the the %, each pattern line will only be invoked if the
# presequisites(s) (items after the :) have the same wildcard match.
# This is unlike a non-% target which will give an error if it
# cannot find its prerequisites.
# 2. On pattern lines the target (the thing before the :) will be rebuilt
# if it is older than any prerequisites to the left of the bar (|), after
# such prerequisites have themselves been rebuilt if necessary. Conversely
# prequisites to the right of the bar (here $(POST) meaning the directory
# where the postable files will be put) will only be rebuilt if they do not
# exist.
# 3. RECIPE LINES must be indented with a TAB character, not spaces.
# 4. $< in the recipe lines resolves to the (first) source file; here
# this is passed to juptyer nbconvert, soffice, or latexmk as the input
# file to be used.
# 5. $(notdir $*) passed to the the --output param of jupyter nbconvert
# helps make the desired output filename in some cases, not explained
# (and probably not needed) here.

# Pattern and recipe to use jupyter nbconvert to generate .html files
# (with images embedded, no _files directory) from .ipynb source files.
# Note this pattern will re-build all .html files if any figure file
# src/jn_figs/*.png is updated, as make cannot tell which .ipynb's use
# which .png's.
$(POST)/%.html: src/ipynbs/%.ipynb $(wildcard src/jn_figs/*.png) | $(POST)
	jupyter nbconvert --to html --embed-images \
	--output-dir $(POST) --output $(notdir $*) $<

# Pattern and recipe to use soffice to generate .pdf files from
# .docx source files.
$(POST)/%.pdf: src/docxs/%.docx | $(POST)
	soffice --headless --convert-to pdf --outdir $(POST) $<

# Pattern and recipe to use soffice to generate .pdf files from
# .pptx source files.
$(POST)/%.pdf: src/pptxs/%.pptx | $(POST)
	soffice --headless --convert-to pdf --outdir $(POST) $<

# Pattern and recipe to use soffice to generate .pdf files from
# .odp (OpenDocument slides) source files.
$(POST)/%.pdf: src/odps/%.odp | $(POST)
	soffice --headless --convert-to pdf --outdir $(POST) $<

# Pattern and recipe to use latexmk to generate .pdf files from
# .tex (Latex) source files (latexmk runs pdflatex or bibtex as
# needed.) Here $* will resolve to the the source file stem and
# $@ will resolve to the target file path, so if the source file
# is paper.tex the recipe commands will be
#   latexmk ... -output-directory=build_latex/paper src/latex/paper.tex
#   cp build_latex/paper/paper.pdf /docs/paper.pdf
# Note this pattern will re-build all latex files if any src/latex/*.bib
# or src/latex_figs/*.png file is updated, as make cannot tell which latex
# files use which .bib or .png's.
$(POST)/%.pdf: src/latex/%.tex $(TEX_DEPS) | $(POST)
	latexmk -pdf -interaction=nonstopmode \
	-output-directory=build_latex/$* $<
	cp build_latex/$*/$*.pdf $@

# Create the POST (docs/) directory if it does not exist.
$(POST):
	mkdir -p $(POST)

# Remove all files to be posted. Do "make clean" to carry this out --
# is not done by "make" or "make all" but can be useful if eg
# filenames are changed to get rid of orphaned to-post files.
clean:
	rm -f $(POST)/*.html $(POST)/*.pdf
	rm -rf build_latex

# (end of Makefile)
