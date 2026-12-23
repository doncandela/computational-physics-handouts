# Makefile for computational-physics-handouts 12/23/26
# (c) 2026 Donald Candela - Licensed under
# CC BY 4.0 (creativecommons.org/licences/by/4.0)

# This Makefile directs make to process several types of source file into
# postable files. Specifically
# (a) jupyter nbconvert is applied to Jupyter Notebook (.ipynb) files to
# give postable HTML (.html) files with embedded images, so no separate
# _files directories should be needed.
# (b) soffice (command-line LibreOffice) is applied to MS Word (.docx),
# MS PowerPoint (.pptx), and LibreOffice Impress (.odp) files to give
# postable PDF (.pdf) files.
# (c) latexmk (Latex build driver, runs multiple passes and bibtex) is
# applied to Latex (.tex) files to give postable PDF (.pdf) files.

# NOTES:
# 1. The conversion programs (jupyter nbconvert, soffice, latexmk) must
# be locally installed (check with "soffice --version", install with
# "sudo apt install ..."). Similarly document classes and packages used
# by .tex source programs must be locally installed.
# 2. The source files (.ipynb, .docx, .pptx, .odp, .tex, .bib., .png)
# must NOT HAVE SPACES in their filenames - spaces would confound the
# wildcard expansion used below.

# Following is more or less as recommended by GenAI 12/17-23/26.  I
# have added comments explaining how things work for those (like me)
# unfamiliar with make.

# Where files to be posted will go. If Github Pages will be used to post
# the files this must be docs.
POST := docs

# These five commands use the $(wildcard <pattern>) function to construct
# space-separated lists of all source files matching the supplied patterns,
# for Jupyter Notebook (.ipynb), MS word (.docx), Powerpoint slide (.pptx),
# LibreOffice Impress slide (.odp), and Latex (.tex) files.
IPYNBS := $(wildcard src/ipynbs/*.ipynb)
DOCXS := $(wildcard src/docxs/*.docx)
PPTXS := $(wildcard src/pptxs/*.pptx)
ODPS := $(wildcard src/odps/*.odp)
TEXS := $(wildcard src/texs/*.tex)

# These two commands use the $(patsubst <pattern>,<replacement>,<list>)
# function along with the source-file lists made above to make lists
# of all the needed HTML and PDF output files.
HTML_OUT := $(patsubst src/ipynbs/%.ipynb,$(POST)/%.html,$(IPYNBS))
PDF_OUT := $(patsubst src/docxs/%.docx,$(POST)/%.pdf,$(DOCXS)) \
           $(patsubst src/pptxs/%.pptx,$(POST)/%.pdf,$(PPTXS)) \
           $(patsubst src/odps/%.ods,$(POST)/%.pdf,$(ODPS)) \
           $(patsubst src/texs/%.tex,$(POST)/%.pdf,$(TEXS))

# .PHONY is a special target used to list commands that must be done
# rather than files that must be made.
.PHONY: all html pdf clean checksums

# all is the first target (as is conventional) and will be done if "make"
# or "make all" is executed.  It causes the needed html and pdf files to
# be made, and checksums to be calculated for each of the output files.
all: html pdf checksums
html: $(HTML_OUT)
pdf: $(PDF_OUT)

# Next are the pattern rules followed by tab-indented recipes for
# satisfying the patterns. NOTE recipe lines must be indented with
# a TAB character, not spaces.

# Pattern and recipe to use jupyter nbconvert to generate .html files
# (with images embedded, no _files directory) from .ipynb source files.
$(POST)/%.html: src/ipynbs/%.ipynb | $(POST)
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
# .ods (OpenDocument slides) source files.
$(POST)/%.pdf: src/odps/%.odp | $(POST)
	soffice --headless --convert-to pdf --outdir $(POST) $<

# Create the POST (docs/) directory if it does not exist.
$(POST):
	mkdir -p $(POST)

# Regenerate the checksum manifest for all files to be posted.
checksums:
	cd $(POST) && sha256sum *.html *.pdf > SHA256SUMS

# Remove all files to be posted. Do "make clean" to carry this out --
# is not done by "make" or "make all" but can be useful if eg
# filenames are changed to get rid of orphaned to-post files.
clean:
	rm -f $(POST)/*.html $(POST)/*.pdf $(POST)/SHA256SUMS

# (end of Makefile)
