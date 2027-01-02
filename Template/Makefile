.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: @@RESEARCH-TITLE@@ Research Suite
# ----------------------------------------------------------------

_PY_                 = python3
_PY_Windows_NT       = python
PYTHON              ?= $(_PY_$(OS))
PY                   = $(PYTHON) -B -X utf8
TASKS                = $(PY) .scripts/tasks
_MODE_WIN_           = PY
_MODE_WIN_UCRT64     = SH
_MODE_WIN_MSYS       = SH
_MODE_WIN_MINGW64    = SH
_MODE_WIN_MINGW32    = SH
_MODE_WIN_CLANG64    = SH
_MODE_WIN_CLANGARM64 = SH
_MODE_               = SH
_MODE_Windows_NT     = $(_MODE_WIN_$(MSYSTEM))
_MODE                = $(_MODE_$(OS))
_UI_SH               = sh .scripts/ui.sh
_UI_PY               = $(PY) .scripts/_ui.py
UI                  ?= $(_UI_$(_MODE))
_NL_SH               = printf '\n'
_NL_PY               = $(PY) -c "print()"
_NL                  = $(_NL_$(_MODE))
_DOC_SH              = if command -v $(PYTHON) > "/dev/null" 2>&1 && [ "$$($(TASKS) check-py 2> "/dev/null" || true)" = "ok" ]; then $(TASKS) doctest; else $(UI) info "Python 3.11+ ausente; pulando doctests."; fi
_DOC_PY              = $(PY) -c "import sys, subprocess; sys.exit(subprocess.call([sys.executable, '-B', '-X', 'utf8', '.scripts/tasks', 'doctest']) if sys.version_info >= (3, 11) else 0)"
DOCTEST_OPTIONAL     = $(_DOC_$(_MODE))

VERSION != $(PY) -c "from pathlib import Path; p=Path('VERSION'); print(p.read_text(encoding='utf-8').strip() if p.exists() else '0.1.0-dev')"

REPEATS ?= 2
TIMEOUT ?= 16
WORKERS ?= 1

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel hooks ci help all \
        bench-all bench-pipeline bench-latex bench-publish bench-research sync-all check-all \
        latex build-latex release-map reports book report ic monolith proposal poster \
        editorial cards minibooks notebooks slides \
        apps impl exp generate \
        bench bench-ic bench-book bench-smoke bench-tables bench-plots bench-artifacts \
        format clang-format prettier format-cpp format-md test setup clean clear distclean clean-results sync-code

all: help

ACTIONS_REPOS = .

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	$(UI) help-header "@@RESEARCH-TITLE@@ - Suíte de Pesquisa & Implementações" "(v$(VERSION))"
	$(UI) help-sec "Pipelines de Benchmark & Publicação:"
	$(UI) help-cmd "bench-publish"    "Benchmark + gera artefatos + compila relatórios (PDFs)"
	$(UI) help-cmd "bench-research"   "Pipeline completo: gera instâncias + benchmark + suíte LaTeX"
	$(UI) help-cmd "bench-all"        "Benchmark completo + sincronização de tabelas/gráficos"
	$(UI) help-cmd "sync-all"         "Sincroniza algoritmos C++, gera artefatos e reconstrói o monólito"
	$(UI) help-cmd "check-all"        "Valida headers C++23, compilação de drivers, testes e sync"
	$(UI) help-sec "Compilação de Relatórios & Livro:"
	$(UI) help-cmd "reports"          "Compila os relatórios da IC (ic.pdf, report.pdf, monolith.pdf, poster.pdf)"
	$(UI) help-cmd "latex"            "Compila os 6 documentos principais da suíte LaTeX"
	$(UI) help-cmd "book"             "Compila exclusivamente a monografia do livro (book.pdf)"
	$(UI) help-cmd "report"           "Compila o relatório formal institucional UFABC (report.pdf)"
	$(UI) help-cmd "ic"               "Compila o texto da IC com leitura limpa (ic.pdf)"
	$(UI) help-cmd "monolith"         "Gera e compila o monólito autocontido para Overleaf (monolith.pdf)"
	$(UI) help-cmd "proposal"         "Compila a proposta do projeto de pesquisa (proposal.pdf)"
	$(UI) help-cmd "poster"           "Compila o pôster do Simpósio de IC da UFABC (poster.pdf)"
	$(UI) help-sec "Artefatos Editoriais Vivos:"
	$(UI) help-cmd "editorial"        "Compila todas as famílias editoriais (cards, minibooks, notebooks, slides)"
	$(UI) help-cmd "cards"            "Compila os cards de referência rápida (latex/cards)"
	$(UI) help-cmd "minibooks"        "Compila os mini-books monotemáticos (latex/minibooks)"
	$(UI) help-cmd "notebooks"        "Compila os cadernos ICPC e Maratona (latex/notebooks)"
	$(UI) help-cmd "slides"           "Compila as apresentações Beamer (latex/slides)"
	$(UI) help-sec "Módulos de Código & Experimentos:"
	$(UI) help-cmd "impl"             "Valida a sintaxe C++23 de todos os headers de algoritmos"
	$(UI) help-cmd "apps"             "Compila e executa as aplicações práticas em applications/"
	$(UI) help-cmd "exp"              "Compila os drivers executáveis de benchmark"
	$(UI) help-cmd "generate"         "Gera instâncias sintéticas de teste"
	$(UI) help-cmd "bench"            "Executa todos os benchmarks (IC e Livro)"
	$(UI) help-cmd "bench-ic"         "Executa e gera exclusivamente os benchmarks da IC (latex/tables)"
	$(UI) help-cmd "bench-book"       "Executa e gera os benchmarks do Livro (latex/book/tables)"
	$(UI) help-cmd "bench-smoke"      "Smoke-test rápido de benchmark"
	$(UI) help-cmd "bench-artifacts"  "Gera tabelas finais e gráficos para LaTeX"
	$(UI) help-sec "Qualidade, Formatação & Git:"
	$(UI) help-cmd "test"             "Executa a suíte de testes de algoritmos e aplicações"
	$(UI) help-cmd "format"           "Formata códigos C++ (clang-format) e documentação (prettier)"
	$(UI) help-cmd "clang-format"     "Formata exclusivamente códigos C++ (.hpp/.cpp)"
	$(UI) help-cmd "prettier"         "Formata exclusivamente arquivos Markdown (.md)"
	$(UI) help-cmd "sync-code"        "Sincroniza implementações C++ com o LaTeX e monólito"
	$(UI) help-cmd "setup"            "Configura os githooks locais e permissões canônicas"
	$(UI) help-sec "Limpeza:"
	$(UI) help-cmd "clean"            "Limpa artefatos de compilação em todos os submódulos"
	$(UI) help-cmd "distclean"        "Expurga tudo incluindo instâncias geradas"
	$(UI) help-cmd "clean-results"    "Remove resultados de medições, tabelas e gráficos gerados"
	$(UI) help-sec "CI/CD & GitHub Actions:"
	$(UI) help-cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"
	$(UI) help-cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"
	$(UI) help-cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"
	$(UI) help-cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"
	$(UI) help-cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"
	$(UI) help-cmd "actions-cancel"   "Cancela todos os runs ativos/travados"
	$(_NL)

### ================================
### BATCH & WORKFLOW COMMANDS
### ================================
bench-all: generate exp bench-pipeline

bench-pipeline: generate exp
	$(MAKE) -C experiments WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) run
	$(MAKE) -C experiments tables
	$(MAKE) -C experiments plots
	$(PY) .scripts/build_monolith.py

bench-publish: exp bench-all reports

bench-research: exp bench-all latex

bench-latex: exp bench-pipeline latex

sync-all: sync-code bench-artifacts
	$(PY) .scripts/build_monolith.py

check-all: impl exp test
	$(PY) .scripts/sync_listings.py --check
	$(PY) .scripts/build_monolith.py --check

### ================================
### FORMATTING & PRETTIER
### ================================
format: format-cpp format-md

clang-format: format-cpp
prettier: format-md

format-cpp:
	$(PY) -c "import os, shutil, subprocess, sys; cf = shutil.which('clang-format'); exts = ('.hpp', '.cpp', '.h', '.c'); files = [os.path.join(r, f) for r, dirs, fs in os.walk('.') for f in fs if f.endswith(exts) and (dirs.__setitem__(slice(None), [d for d in dirs if not d.startswith('.')]) or True)]; sys.exit(0 if (not cf or not files) else subprocess.call([cf, '-i', *files]))"

format-md:
	$(PY) -c "import shutil, subprocess; cmd = ([shutil.which('prettier')] if shutil.which('prettier') else ([shutil.which('npx'), '--yes', 'prettier'] if shutil.which('npx') else [])); cmd and subprocess.run([*cmd, '--write', '**/*.{md,json,jsonc,yml,yaml,html,css}', '--ignore-path', '.gitignore'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)"

### ================================
### REPO CONFIGURATION & HOOKS
### ================================
setup: hooks

### ================================
### LATEX SUITE
### ================================
latex:
	$(MAKE) -C latex all

build-latex: sync-code latex
	$(PY) -c "from pathlib import Path; import shutil; dst = Path('dist'); dst.mkdir(parents=True, exist_ok=True); [shutil.copy2(p, dst / p.name) for p in Path('latex').glob('*.pdf')]"

release-map:
	$(PY) -c "print('\n'.join(f'latex/{n}.tex\t{n}.pdf' for n in ('book', 'ic', 'monolith', 'poster', 'proposal', 'report')))"

reports:
	$(MAKE) -C latex reports

book:
	$(MAKE) -C latex book

report:
	$(MAKE) -C latex report

ic:
	$(MAKE) -C latex ic

monolith:
	$(MAKE) -C latex monolith

proposal:
	$(MAKE) -C latex proposal

poster:
	$(MAKE) -C latex poster

editorial:
	$(MAKE) -C latex editorial

cards:
	$(MAKE) -C latex cards

minibooks:
	$(MAKE) -C latex minibooks

notebooks:
	$(MAKE) -C latex notebooks

slides:
	$(MAKE) -C latex slides

sync-code:
	$(PY) .scripts/sync_listings.py
	$(PY) .scripts/build_monolith.py

### ================================
### IMPLEMENTATIONS & BENCHMARKS
### ================================
apps:
	$(MAKE) -C applications build

impl:
	$(MAKE) -C implementations check

exp:
	$(MAKE) -C experiments drivers

generate:
	$(MAKE) -C experiments generate

bench: exp
	$(MAKE) -C experiments WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) run

bench-ic: exp
	$(MAKE) -C experiments WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) ic

bench-book: exp
	$(MAKE) -C experiments WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) book

bench-smoke: exp
	$(MAKE) -C experiments bench-smoke

bench-tables:
	$(MAKE) -C experiments tables

bench-plots:
	$(MAKE) -C experiments plots

bench-artifacts: bench-tables bench-plots

test:
	$(MAKE) -C implementations test
	$(MAKE) -C applications test

### ================================
### CLEANING
### ================================
clean:
	$(MAKE) -C latex distclean
	$(MAKE) -C applications clean
	$(MAKE) -C implementations clean
	$(MAKE) -C experiments clean
	$(PY) -c "from pathlib import Path; import os, shutil; [shutil.rmtree(p, ignore_errors=True) for p in map(Path, ('.venv', 'bin', 'build', 'dist', '.tmp')) if p.exists()]; [p.unlink(missing_ok=True) for p in Path('.').glob('*.log')]; names = {'__pycache__', '.pytest_cache', '.ruff_cache', '.mypy_cache'}; [shutil.rmtree(Path(r) / d, ignore_errors=True) for r, dirs, _ in os.walk('.') for d in list(dirs) if d in names]"

clear: clean

distclean: clean
	$(MAKE) -C experiments distclean

clean-results:
	$(MAKE) -C experiments clean-results

hooks:
	$(UI) step "Configurando ganchos Git (.githooks)..."
	$(TASKS) hooks .
	$(UI) ok "core.hooksPath -> .githooks"

ci: test
	$(UI) ok "Pipeline local CI concluído"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	$(PY) .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	$(PY) .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	$(PY) .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	$(PY) .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	$(PY) .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	$(PY) .scripts/actions.py cancel $(ACTIONS_REPOS)
