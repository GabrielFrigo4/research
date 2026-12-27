.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Research Hub Orchestrator
# ----------------------------------------------------------------

_PY_           = python3
_PY_Windows_NT = python
PYTHON        ?= $(_PY_$(OS))
PY  = $(PYTHON) -B -X utf8
UI  = $(PY) .scripts/_ui.py
HUB = $(PY) .scripts/hub.py

REPOS         = "Network Flow"
ACTIONS_REPOS = . "Network Flow" Template

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel \
	help clone pull upgit status test audit format prettier lint-format hooks ci main clean \
	books build-latex release-map sync-template sync-template-check

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	$(UI) help-header "Research Hub - Orquestrador de Pesquisa Cientifica"
	$(UI) help-sec "Sincronizacao & Submodulos:"
	$(UI) help-cmd "clone"            "Inicializa e atualiza submodulos de pesquisa recursivamente"
	$(UI) help-cmd "main"             "Alterna todos os submodulos clonados para a branch main"
	$(UI) help-cmd "pull"             "Atualiza submodulos com seus remotos no GitHub"
	$(UI) help-cmd "upgit"            "Atualiza todos os repositorios Git encontrados recursivamente"
	$(UI) help-sec "Publicacao & Livros:"
	$(UI) help-cmd "books"            "Compila todos os livros de pesquisa ativos em dist/"
	$(UI) help-cmd "build-latex"      "Contrato de CI para compilar livros federados em dist/"
	$(UI) help-cmd "release-map"      "Mapeia origens de livros para publicacao em Release"
	$(UI) help-sec "Diagnostico & Status:"
	$(UI) help-cmd "status"           "Exibe status Git do ecossistema de pesquisa"
	$(UI) help-cmd "hooks"            "Configura e aplica permissoes canonicas em .githooks"
	$(UI) help-sec "Qualidade & Testes:"
	$(UI) help-cmd "test"             "Valida integridade e scripts locais"
	$(UI) help-cmd "audit"            "Executa auditoria estatica de integridade, submodulos e padroes"
	$(UI) help-cmd "format"           "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"
	$(UI) help-cmd "prettier"         "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"
	$(UI) help-cmd "lint-format"      "Valida formatacao recursiva sem alterar arquivos"
	$(UI) help-cmd "ci"               "Executa pipeline local de validacao"
	$(UI) help-sec "Manutencao & Limpeza:"
	$(UI) help-cmd "clean"            "Remove artefatos temporarios, caches e ambientes virtuais (.venv)"
	$(UI) help-sec "CI/CD & GitHub Actions:"
	$(UI) help-cmd "actions"          "Resumo enxuto dos ultimos runs de CI/CD (via gh)"
	$(UI) help-cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"
	$(UI) help-cmd "actions-logs"     "Exibe logs de falha dos ultimos runs (via gh)"
	$(UI) help-cmd "actions-logs-all" "Exibe log completo de todos os ultimos runs (via gh)"
	$(UI) help-cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"
	$(UI) help-cmd "actions-cancel"   "Cancela todos os runs ativos/travados"
	$(UI) help-sec "Templates:"
	$(UI) help-cmd "sync-template"       "Propaga Template para o hub (ONLY=...)"
	$(UI) help-cmd "sync-template-check" "Verifica drift do hub em relacao ao Template"

### ================================
### SUBMODULES ORCHESTRATION
### ================================
clone:
	$(HUB) clone

main:
	$(HUB) main

pull:
	$(HUB) pull

upgit:
	$(HUB) upgit

status:
	$(HUB) status

### ================================
### QUALITY GATES & AUDIT
### ================================
hooks:
	$(HUB) hooks

test:
	$(HUB) test

audit:
	$(HUB) audit

format:
	$(HUB) prettier

prettier: format

lint-format:
	$(HUB) prettier --check

ci: test audit lint-format status
	$(UI) ok "Pipeline local aprovada!"

### ================================
### FEDERATED BOOKS PIPELINE
### ================================
books: build-latex

build-latex:
	$(PY) .scripts/discover_books.py --build

release-map:
	$(PY) .scripts/discover_books.py --map

### ================================
### CLEANUP
### ================================
clean:
	$(HUB) clean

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

sync-template:
	$(HUB) sync-template --only "$(ONLY)"

sync-template-check:
	$(HUB) sync-template --check --only "$(ONLY)"
