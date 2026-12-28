.DEFAULT_GOAL := help

PYTHON ?= python3

.PHONY: study2 check-study2 ms
study2: # Regenerate the YouGov and Texas Lyceum tables (Tables 3–5)
	$(PYTHON) scripts/py/study2.py

check-study2: # Check the published models and Texas news-source sensitivity
	$(PYTHON) scripts/py/study2.py --check
	$(PYTHON) -B -m unittest discover -s scripts/py -p test_study2.py

ms: # Compile the local author draft from the checked-in exhibits
	cd ms && latexmk -pdf -interaction=nonstopmode -halt-on-error partisan_gap.tex

.PHONY: update
update: # Update tables and figures in the submodule by copying from ./figs and ./tabs
update:
	@echo "+ $@"
	@echo "+ Updating tables..."
	cp -a tabs/. overleaf-partisan-gap/tabs/.
	@echo "+ Updating figures..."
	cp -a figs/. overleaf-partisan-gap/figs/.

.PHONY: help
help: # Show Help
	@egrep -h '\s#\s' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?# "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
