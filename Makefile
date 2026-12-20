.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Research Hub Orchestrator
# ----------------------------------------------------------------

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel help clone pull upgit status test audit format prettier lint-format hooks ci main clean \
        books build-latex release-map

REPOS = "Network Flow"

ACTIONS_REPOS = . "Network Flow" Template
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  Research Hub — Orquestrador de Pesquisa Científica\n"; \
	_ui_help_sec "Sincronização & Submódulos:"; \
	_ui_help_cmd "clone"          "Inicializa e atualiza submódulos de pesquisa recursivamente"; \
	_ui_help_cmd "main"           "Alterna todos os submódulos clonados para a branch main"; \
	_ui_help_cmd "pull"           "Atualiza submódulos com seus remotos no GitHub"; \
	_ui_help_cmd "upgit"          "Atualiza todos os repositórios Git encontrados recursivamente"; \
	_ui_help_sec "Publicação & Livros:"; \
	_ui_help_cmd "books"          "Compila todos os livros de pesquisa ativos em dist/"; \
	_ui_help_cmd "build-latex"    "Contrato de CI para compilar livros federados em dist/"; \
	_ui_help_cmd "release-map"    "Mapeia origens de livros para publicação em Release"; \
	_ui_help_sec "Diagnóstico & Status:"; \
	_ui_help_cmd "status"         "Exibe status Git do ecossistema de pesquisa"; \
	_ui_help_cmd "hooks"          "Configura e aplica permissões canônicas em .githooks"; \
	_ui_help_sec "Qualidade & Testes:"; \
	_ui_help_cmd "test"           "Valida integridade e scripts locais"; \
	_ui_help_cmd "audit"          "Executa auditoria estática de integridade, submódulos e padrões"; \
	_ui_help_cmd "format"         "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"; \
	_ui_help_cmd "prettier"       "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"; \
	_ui_help_cmd "lint-format"    "Valida formatação recursiva sem alterar arquivos"; \
	_ui_help_cmd "ci"             "Executa pipeline local de validação"; \
	_ui_help_sec "Manutenção & Limpeza:"; \
	_ui_help_cmd "clean"          "Remove artefatos temporários, caches e ambientes virtuais (.venv)"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### SUBMODULES ORCHESTRATION
### ================================
clone:
	$(UI) step "Inicializando submódulos do Research..."
	git submodule update --init --recursive
	$(UI) ok "Submódulos inicializados com sucesso!"
	$(MAKE) main

main:
	echo "🌿 Alternando submódulos para a branch main..."
	for r in $(REPOS); do \
		if [ -e "$$r/.git" ]; then \
			echo "  🌿 $$r -> main"; \
			git -C "$$r" checkout main 2> "/dev/null" || git -C "$$r" switch main 2> "/dev/null" || $(UI) warn "$$r: falha ao alternar para main."; \
		else \
			echo "  ⏭️  $$r: não clonado, pulando."; \
		fi; \
	done
	$(UI) ok "Submódulos ativos configurados na branch main!"
pull: main
	$(UI) step "Sincronizando submódulos de pesquisa..."
	git submodule update --remote --merge
	$(UI) ok "Submódulos sincronizados!"
upgit:
	$(UI) step "Atualizando repositórios Git..."
	find . \( -type d -name ".git" -print -prune \) -o \( -type f -name ".git" -print \) 2> "/dev/null" | awk '{ n=split($$0, a, "/"); print n, $$0 }' | sort -n -k1,1 | cut -d' ' -f2- | while read -r g; do \
		d="$$(dirname "$$g")"; \
		echo "# ----------------------------------------------------------------"; \
		echo "# $$d"; \
		echo "# ----------------------------------------------------------------"; \
		git -C "$$d" pull --ff-only 2> "/dev/null" || git -C "$$d" pull || $(UI) warn "Falha ao atualizar $$d"; \
		echo ""; \
	done
	$(UI) ok "Repositórios Git atualizados!"
status:
	echo "📊 Status dos Submódulos do Research:"
	git submodule status

### ================================
### QUALITY GATES & AUDIT
### ================================
hooks:
	chmod 0755 .githooks/* 2> "/dev/null" || true
	git config core.hooksPath .githooks
	$(UI) ok "Hooks configurados com sucesso em .githooks!"
test:
	$(UI) step "Validando integridade e scripts de automação..."
	find . -type f -name "*.sh" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" -exec sh -n {} +
	if [ -d ".githooks" ]; then \
		find .githooks -type f -exec sh -n {} +; \
	fi
	$(UI) ok "Validação concluída!"
audit: test
	$(UI) step "Executando auditoria estática de integridade e padrões..."
	git submodule status | while read -r sha path rest; do \
		case "$$sha" in \
			U*) $(UI) err "Conflito no submódulo: $$path" >&2; exit 1 ;; \
		esac; \
	done
	if [ -d ".githooks" ]; then \
		for h in .githooks/*; do \
			if [ -f "$$h" ] && [ ! -x "$$h" ]; then \
				$(UI) err "Gancho sem permissão executável: $$h" >&2; \
				exit 1; \
			fi; \
		done; \
	fi
	_tmp=$$(git ls-files | grep -E '(__pycache__/|\.pyc$$|\.DS_Store$$|\.bak$$|\.swp$$|\.tmp$$)' || true); \
	if [ -n "$$_tmp" ]; then \
		$(UI) err "Arquivos temporários rastreados: $$_tmp" >&2; \
		exit 1; \
	fi
	git ls-files | while IFS= read -r p; do \
		if [ -f "$$p" ] && grep -q -E '^(<<<<<<< |>>>>>>> )' "$$p" 2> "/dev/null"; then \
			$(UI) err "Marcador de conflito encontrado em: $$p" >&2; \
			exit 1; \
		fi; \
	done
	$(UI) ok "Auditoria estática aprovada!"
format:
	echo "🎨 Formatando arquivos (MD, JSON, YAML, HTML, CSS) com Prettier recursivamente..."
	if command -v prettier > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec prettier --write {} +; \
		$(UI) ok "Todos os arquivos do Research foram formatados recursivamente!"; \
	elif command -v npx > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec npx --yes prettier --write {} +; \
		$(UI) ok "Todos os arquivos do Research foram formatados recursivamente!"; \
	else \
		$(UI) warn "Prettier não encontrado no PATH."; \
	fi

prettier: format

lint-format:
	$(UI) step "Validando formatação (MD, JSON, YAML, HTML, CSS) com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec prettier --check {} +; \
		$(UI) ok "Formatação 100% em conformidade!"; \
	elif command -v npx > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec npx --yes prettier --check {} +; \
		$(UI) ok "Formatação 100% em conformidade!"; \
	else \
		$(UI) info "Prettier não instalado; pulando validação."; \
	fi

ci: test audit lint-format status
	$(UI) ok "Pipeline local aprovada!"
### ================================
### FEDERATED BOOKS PIPELINE
### ================================
books: build-latex

build-latex:
	python3 .scripts/discover_books.py --build

release-map:
	python3 .scripts/discover_books.py --map

### ================================
### CLEANUP
### ================================
clean:
	$(UI) step "Limpando artefatos, caches e ambientes virtuais no Research..."
	for r in $(REPOS) "Template"; do \
		if [ -e "$$r/Makefile" ]; then \
			(cd "$$r" && $(MAKE) clean) 2> "/dev/null" || true; \
		fi; \
	done
	rm -rf .venv dist/
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2> "/dev/null" || true
	$(UI) ok "Limpeza do Research concluída!"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)

sync-template:
	if [ -n "$(ONLY)" ]; then \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --workspace-root . --only "$(ONLY)"; \
	else \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --workspace-root .; \
	fi

sync-template-check:
	if [ -n "$(ONLY)" ]; then \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --check --workspace-root . --only "$(ONLY)"; \
	else \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --check --workspace-root .; \
	fi
