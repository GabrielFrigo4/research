.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: @@RESEARCH-TITLE@@ — Mini-Books Monotemáticos
# ----------------------------------------------------------------

LATEXMK  = latexmk
LUALATEX = lualatex
BIBTEX   = bibtex

SOURCES != find . -maxdepth 1 -name "*.tex" -exec basename {} \; 2> "/dev/null" | sort || true

.PHONY: default help all clean clear distclean

default: help

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	_e="$$(awk 'BEGIN{printf "%c",27}')"; \
	cmd() { printf "    $${_e}[36mmake %-14s$${_e}[0m %s\n" "$$1" "$$2"; }; \
	printf "\n  $${_e}[1;37m@@RESEARCH-TITLE@@ — Mini-Books Monotemáticos$${_e}[0m\n"; \
	printf "  ============================================================\n"; \
	cmd "all"       "Compila todos os documentos .tex deste diretório"; \
	cmd "clean"     "Remove pasta build/ e arquivos temporários (.aux, .log)"; \
	cmd "distclean" "Remove temporários e PDFs gerados neste diretório"; \
	echo ""

### ================================
### COMPILATION
### ================================
all:
	if [ -z "$(SOURCES)" ]; then \
		printf "%s\n" "-> [minibooks] Nenhum arquivo .tex encontrado (aguardando criação de artefatos)."; \
		exit 0; \
	fi; \
	mkdir -p build; \
	for src in $(SOURCES); do \
		base="$${src%.tex}"; \
		pdf="$${base}.pdf"; \
		printf "%s" "-> Compilando minibooks/$${pdf}... "; \
		if command -v $(LATEXMK) > "/dev/null" 2>&1; then \
			TEXINPUTS="..:" BIBINPUTS="..:" $(LATEXMK) -lualatex -silent -interaction=nonstopmode -outdir=build "$${src}" > "/dev/null" 2>&1 || true; \
		else \
			TEXINPUTS="..:" BIBINPUTS="..:" $(LUALATEX) -interaction=batchmode -output-directory=build "$${src}" > "/dev/null" 2>&1 || true; \
			TEXINPUTS="..:" BIBINPUTS="..:" $(BIBTEX) "build/$${base}.aux" > "/dev/null" 2>&1 || true; \
			TEXINPUTS="..:" BIBINPUTS="..:" $(LUALATEX) -interaction=batchmode -output-directory=build "$${src}" > "/dev/null" 2>&1 || true; \
			TEXINPUTS="..:" BIBINPUTS="..:" $(LUALATEX) -interaction=batchmode -output-directory=build "$${src}" > "/dev/null" 2>&1 || true; \
		fi; \
		if [ ! -f "build/$${pdf}" ]; then \
			printf "%s\n" "[FAIL]"; \
			awk '/^!/{found=1; if (prev_n && prev_n > last_n) print prev; print; rem=4; last_n=NR; prev=$$0; prev_n=NR; next} rem>0{print; rem--; last_n=NR} {prev=$$0; prev_n=NR} END{exit(found ? 0 : 1)}' "build/$${base}.log" >&2 || tail -n 25 "build/$${base}.log" >&2 || true; \
			exit 1; \
		fi; \
		cp "build/$${pdf}" "$${pdf}"; \
		printf "%s\n" "[OK]"; \
	done

### ================================
### CLEANUP
### ================================
clean:
	rm -rf build
	rm -f *.aux *.log *.out *.toc *.bbl *.blg *.nav *.snm *.vrb *.synctex.gz *.fls *.fdb_latexmk

clear: clean

distclean: clean
	rm -f *.pdf
	if command -v $(LATEXMK) > "/dev/null" 2>&1; then $(LATEXMK) -C > "/dev/null" 2>&1 || true; fi
