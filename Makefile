.PHONY: build pdf docx odt clean clean-one all help docker-build

include mk/engine.mk

# Docker images
DOCKER_IMAGE_LATEX          = ruasdoipiranga-latex:latest
DOCKERFILE                  = containers/Dockerfile
# Overleaf-compatible mirror image (see containers/Dockerfile.overleaf for
# why we don't use Overleaf's own gated image, and which TeX Live year).
DOCKER_IMAGE_LATEX_OVERLEAF = ruasdoipiranga-latex-overleaf:latest
DOCKERFILE_OVERLEAF         = containers/Dockerfile.overleaf
# Pinned by digest (was pandoc/core:latest as of 2026-06-13) for reproducible
# builds over time. To update deliberately: `docker pull pandoc/core:latest`,
# then replace the digest with the new `docker image inspect ... --format
# '{{.RepoDigests}}'` value.
DOCKER_IMAGE_PANDOC = pandoc/core@sha256:8d7467e8ee40b0365a344c3d41067d6d2349da52e9961e4229f331094806fb14

# ENGINE (from mk/engine.mk) selects which image/Dockerfile a PDF build uses,
# and the PDF filename reflects the choice so both can coexist:
#   make pdf texlive   (default) -> livros/<livro>/main.pdf
#   make pdf overleaf             -> livros/<livro>/main-overleaf.pdf
ifeq ($(ENGINE),overleaf)
BUILD_IMAGE      = $(DOCKER_IMAGE_LATEX_OVERLEAF)
BUILD_DOCKERFILE = $(DOCKERFILE_OVERLEAF)
PDF_SUFFIX       = -overleaf
else
BUILD_IMAGE      = $(DOCKER_IMAGE_LATEX)
BUILD_DOCKERFILE = $(DOCKERFILE)
PDF_SUFFIX       =
endif

# Default metadata for docx/odt exports; override per book if needed, e.g.
#   make docx LIVRO=<folder> TITLE="Outro Titulo" AUTHOR="Outro Autor"
TITLE  ?= Ruas do Ipiranga e Historia do Brasil
AUTHOR ?= Antonio

# Run containers as the host user so generated files aren't owned by root
DOCKER_UID = $(shell id -u)
DOCKER_GID = $(shell id -g)
DOCKER_RUN = docker run --rm --user "$(DOCKER_UID):$(DOCKER_GID)"

# Find all book folders under livros/ (each holds its own main.tex)
LIVROS = $(shell find livros -mindepth 1 -maxdepth 1 -type d | xargs -n1 basename | sort)

# Guarda comum a todos os alvos que recebem LIVRO=<pasta>.
#
# O motivo de existir: um LIVRO errado NAO dava um erro util. O Docker CRIA o
# caminho que nao existe -- tanto o -w do build quanto a origem do -v dos
# exports -- e cria como root, porque o --user so vale para o processo, nao
# para a montagem. A pasta fantasma entao entrava em $(LIVROS) e passava a
# aparecer no `make help` e no `make all`, e o usuario nao conseguia apagar
# sem sudo. Foi assim que nasceu um "livros/livros/" aqui.
#
# Conferir a pasta ANTES de chamar o Docker mata o problema na origem, e de
# quebra troca o "Could not find file 'main.tex'" do latexmk por uma mensagem
# que diz qual pasta faltou e quais existem.
define check-livro
	@if [ -z "$(LIVRO)" ]; then \
		echo "Erro: informe a pasta do livro com LIVRO=<pasta>"; \
		echo "Livros disponiveis:"; \
		for l in $(LIVROS); do echo "  - $$l"; done; \
		exit 1; \
	fi
	@if [ ! -d "livros/$(LIVRO)" ]; then \
		echo "Erro: nao existe a pasta livros/$(LIVRO)"; \
		echo "Livros disponiveis:"; \
		for l in $(LIVROS); do echo "  - $$l"; done; \
		echo "Dica: LIVRO leva so o nome da pasta, sem o 'livros/' na frente."; \
		exit 1; \
	fi
endef

help:
	@echo "First-time setup: nothing to do -- the LaTeX image is built automatically"
	@echo "the first time you build a book. That first run takes several minutes;"
	@echo "later runs reuse the image. To build (or rebuild) the image on demand:"
	@echo "  make docker-build               Build the texlive LaTeX image (default engine)"
	@echo "  make docker-build overleaf       Build the Overleaf-mirror LaTeX image"
	@echo ""
	@echo "Available books:"
	@for l in $(LIVROS); do echo "  - $$l"; done
	@echo ""
	@echo "Commands (from the project root):"
	@echo "  make build LIVRO=<folder> [texlive|overleaf]   Build a book's PDF (alias: make pdf)"
	@echo "  make docx  LIVRO=<folder>       Export a book to DOCX"
	@echo "  make odt   LIVRO=<folder>       Export a book to ODT"
	@echo "  make all   [texlive|overleaf]   Build PDFs for every book"
	@echo "  make clean                      Remove build artifacts for every book"
	@echo ""
	@echo "Engine choice for the PDF build (texlive is the default):"
	@echo "  make pdf LIVRO=<folder> texlive    -> livros/<folder>/main.pdf"
	@echo "  make pdf LIVRO=<folder> overleaf   -> livros/<folder>/main-overleaf.pdf"
	@echo ""
	@echo "Or, from inside livros/<folder>/ itself:"
	@echo "  make pdf [texlive|overleaf] | make docx | make odt | make clean"

# Build the LaTeX image used to compile every book.
# Usage: make docker-build [texlive|overleaf]  (texlive is the default)
docker-build:
	docker build -t $(BUILD_IMAGE) -f $(BUILD_DOCKERFILE) .

# Build a specific book's PDF using latexmk inside Docker.
# Usage: make build LIVRO=ruas-do-ipiranga-e-historia-do-brasil [texlive|overleaf]
build:
	$(check-livro)
	@if ! docker image inspect $(BUILD_IMAGE) >/dev/null 2>&1; then \
		echo ""; \
		echo "LaTeX image '$(BUILD_IMAGE)' not found locally -- building it now."; \
		echo ">> This is a ONE-TIME setup: it downloads a full TeX Live"; \
		echo ">> distribution, so expect several minutes (and a few GB) of wait."; \
		echo ">> Every build after this one reuses the image and starts right away."; \
		echo ""; \
		$(MAKE) docker-build ENGINE=$(ENGINE); \
		echo ""; \
		echo ">> Image ready. Proceeding with the book build..."; \
		echo ""; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd):/workdir" -w /workdir/livros/$(LIVRO) $(BUILD_IMAGE) latexmk -pdf -interaction=nonstopmode -jobname=main$(PDF_SUFFIX) main.tex
	@echo ">> Generated: livros/$(LIVRO)/main$(PDF_SUFFIX).pdf (engine: $(ENGINE))"

# Alias so `make pdf LIVRO=...` reads the same as the per-book `make pdf`
pdf: build

# Convert a book's LaTeX to DOCX (MS Word)
docx:
	$(check-livro)
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.docx --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"
	@echo ">> Generated: livros/$(LIVRO)/main.docx"

# Convert a book's LaTeX to ODT (LibreOffice)
odt:
	$(check-livro)
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.odt --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"
	@echo ">> Generated: livros/$(LIVRO)/main.odt"

# Build every book's PDF
# Usage: make all [texlive|overleaf]
all:
	@for l in $(LIVROS); do \
		echo "Building $$l..."; \
		$(MAKE) build LIVRO=$$l ENGINE=$(ENGINE); \
	done

# Remove build artifacts for a single book
# Usage: make clean-one LIVRO=ruas-do-ipiranga-e-historia-do-brasil
#
# Note: os PRODUTOS do build -- main.pdf, main-overleaf.pdf, main.docx e
# main.odt -- NAO sao removidos aqui. Todos os quatro sao entregaveis
# versionados (veja o .gitignore, que abre excecao para livros/**/*.pdf, e
# documentacao/index.org): apagar qualquer um deles deixaria um arquivo
# rastreado pelo git sumindo do diretorio de trabalho a cada `make clean`.
# Os quatro sao regerados por `make pdf`/`make docx`/`make odt`, que
# sobrescrevem no lugar. O que sai daqui e so o entulho intermediario do
# LaTeX (.aux, .log, .fls, ...), que o .gitignore ja mantem fora do repo.
clean-one:
	$(check-livro)
	rm -rf livros/$(LIVRO)/*.aux livros/$(LIVRO)/*.log livros/$(LIVRO)/*.out livros/$(LIVRO)/*.toc livros/$(LIVRO)/*.lof livros/$(LIVRO)/*.lot \
		livros/$(LIVRO)/*.bbl livros/$(LIVRO)/*.blg livros/$(LIVRO)/*.fls livros/$(LIVRO)/*.fdb_latexmk livros/$(LIVRO)/*.synctex.gz \
		livros/$(LIVRO)/*.pdfxref

# Remove build artifacts for every book
clean:
	@for l in $(LIVROS); do \
		echo "Cleaning $$l..."; \
		$(MAKE) clean-one LIVRO=$$l; \
	done
