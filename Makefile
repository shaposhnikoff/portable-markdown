# Markdown -> Portable Markdown (PMD) -> PDF/SVG
#
#   make tools   install the pmd CLI at the pinned revision
#   make         compile, validate, record layout, render PDF
#   make clean

PMD_REPO ?= https://github.com/portable-markdown/pmd-rs
PMD_REV  ?= 9af0341895e5a3bd9ab68537b6cd4c1aacef1370
PMD      ?= pmd

SRC   := cv/cv.md
OUT   := build
NAME  := cv

.PHONY: all tools compile check record pdf svg json clean

all: pdf

tools:
	cargo install --git $(PMD_REPO) --rev $(PMD_REV) --locked pmd-cli

# Markdown -> PMD (compiler notes go to stderr; an invalid result is not written)
$(OUT)/$(NAME).draft.pmd: $(SRC)
	@mkdir -p $(OUT)
	$(PMD) compile $< $@

compile: $(OUT)/$(NAME).draft.pmd

check: $(OUT)/$(NAME).draft.pmd
	$(PMD) check $<

# Freeze line and page breaks into the %PMD:layout section
$(OUT)/$(NAME).pmd: $(OUT)/$(NAME).draft.pmd check
	$(PMD) record $< $@
	$(PMD) check $@

record: $(OUT)/$(NAME).pmd

# pdf/svg paint from the recorded layout, so every viewer gets the same pages
pdf: $(OUT)/$(NAME).pmd
	$(PMD) pdf $< $(OUT)/$(NAME).pdf

svg: $(OUT)/$(NAME).pmd
	@mkdir -p $(OUT)/svg
	$(PMD) svg $< $(OUT)/svg

json: $(OUT)/$(NAME).pmd
	$(PMD) json $< > $(OUT)/$(NAME).json

clean:
	rm -rf $(OUT)
