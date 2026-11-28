---
description: Padrões de documentação LaTeX e integridade acadêmica para @@RESEARCH-TITLE@@.
globs: "latex/**/*.tex"
always_on: true
---

# Diretrizes de LaTeX & Documentação Acadêmica

1. **Congelamento dos Artefatos da IC (Regra Soberana):** Quando a Iniciação Científica for concluída e entregue à instituição, os documentos `latex/proposal.tex`, `latex/report.tex`, `latex/ic.tex`, `latex/monolith.tex`, `latex/poster.tex`, `latex/sections/`, `latex/tables/` e `latex/figures/` devem ser marcados como **congelados**. Após o congelamento, é proibido editar manualmente seu texto, resultados, tabelas ou layout sem ordem explícita do usuário (mantendo apenas `make sync-code` para eventuais correções nos códigos originais da IC). Toda evolução contínua concentra-se em `latex/book.tex`, `latex/book/` e nas famílias editoriais vivas (`cards/`, `minibooks/`, `notebooks/`, `slides/`).
2. **Compilação Idempotente (LuaLaTeX / PDF 2.0):** Compilação gerenciada via `latexmk -lualatex` através do `make latex` ou `make book`.
3. **Sincronização C++ ↔ Apêndices:** Nunca edite apêndices de código manualmente. Sempre altere os arquivos em `implementations/` e execute `make sync-code`.
4. **Estrutura Modular:** Capítulos isolados em `book/chapters/`, seções da IC em `sections/` e bibliografia BibTeX unificada em `common/references.bib`.
5. **Clean Code & Tipografia:** Evitar pacotes conflitantes e seguir os padrões tipográficos canônicos da UFABC e da classe `book`.
6. **Estilo Textual Estrito (`Linguagem.txt`) & O Teste do Leitor Não-Nativo:**
    - **Regra de Ouro:** Qualquer leitor não nativo na língua portuguesa (ou ferramenta de tradução acadêmica) deve ser capaz de ler o texto técnico diretamente sem se confundir. O conteúdo formal já é denso; o texto deve ser uma lente transparente para a matemática.
    - **IC / Relatórios (`ic.tex`, `report.tex`, `sections/`):** Linguagem não complexa, estritamente acadêmica, sem florear, pouco rebuscada, sem palavras extras ("vale ressaltar", "com o intuito de"), mais matemática e direta.
    - **Livro (`book.tex`, `book/chapters/`):** Mesma sobriedade de IC/Relatório (sem floreios, pouco rebuscada, direta e matemática), porém sem restrição de páginas para aprofundamento das demonstrações e intuições.
7. **Precisão Terminológica Matemática Estrita:** Evite utilizar termos de áreas aprofundadas da matemática (_isomórfico_, _topologia_, _canônico_, _geométrico_, _convergência_, _invariante_) como meros sinônimos estéticos ou figuras retóricas fora de suas definições formais exatas.
8. **Numeração dos Apêndices de Código:** Em `latex/appendices/`, a dezena do prefixo segue as Partes do Livro: `00` arquitetura, `1x` Parte I, `2x` Parte II, `3x` Parte III, `4x` Parte IV, `5x` Parte V e `99` repositório (`99_github.tex`). Todo novo apêndice de código deve ser registrado em `.scripts/sync_listings.py` e incluído em `book.tex` em ordem crescente de prefixo.
