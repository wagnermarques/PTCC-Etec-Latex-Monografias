.PHONY: build-tcc pdf-tcc docx-tcc odt-tcc clean-one-tcc clean-tcc all-tcc help docker-build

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
#   make pdf texlive   (default) -> monografias/<aluno>/main.pdf
#   make pdf overleaf             -> monografias/<aluno>/main-overleaf.pdf
ifeq ($(ENGINE),overleaf)
BUILD_IMAGE      = $(DOCKER_IMAGE_LATEX_OVERLEAF)
BUILD_DOCKERFILE = $(DOCKERFILE_OVERLEAF)
PDF_SUFFIX       = -overleaf
else
BUILD_IMAGE      = $(DOCKER_IMAGE_LATEX)
BUILD_DOCKERFILE = $(DOCKERFILE)
PDF_SUFFIX       =
endif

# Default metadata for docx/odt exports; override per monografia if needed,
# e.g. make docx-tcc ALUNO=<folder> TITLE="Outro Titulo" AUTHOR="Outro Autor"
TITLE  ?= Trabalho de Conclusao de Curso
AUTHOR ?= Autor

# Run containers as the host user so generated files aren't owned by root
DOCKER_UID = $(shell id -u)
DOCKER_GID = $(shell id -g)
DOCKER_RUN = docker run --rm --user "$(DOCKER_UID):$(DOCKER_GID)"

# Find all monografia (TCC) folders under monografias/, one per aluno.
ALUNOS = $(shell find monografias -mindepth 1 -maxdepth 1 -type d | xargs -n1 basename | sort)

# Guarda comum a todos os alvos que recebem ALUNO=<pasta>.
#
# O motivo de existir: um ALUNO errado NAO dava um erro util. O Docker CRIA o
# caminho que nao existe -- tanto o -w do build quanto a origem do -v dos
# exports -- e cria como root, porque o --user so vale para o processo, nao
# para a montagem. A pasta fantasma entao entrava em $(ALUNOS) e passava a
# aparecer no `make help` e no `make all-tcc`, e o usuario nao conseguia
# apagar sem sudo.
#
# Conferir a pasta ANTES de chamar o Docker mata o problema na origem, e de
# quebra troca o "Could not find file 'main.tex'" do latexmk por uma mensagem
# que diz qual pasta faltou e quais existem.
define check-aluno
	@if [ -z "$(ALUNO)" ]; then \
		echo "Erro: informe a pasta do aluno com ALUNO=<pasta>"; \
		echo "Monografias disponiveis:"; \
		for a in $(ALUNOS); do echo "  - $$a"; done; \
		exit 1; \
	fi
	@if [ ! -d "monografias/$(ALUNO)" ]; then \
		echo "Erro: nao existe a pasta monografias/$(ALUNO)"; \
		echo "Monografias disponiveis:"; \
		for a in $(ALUNOS); do echo "  - $$a"; done; \
		echo "Dica: ALUNO leva so o nome da pasta, sem o 'monografias/' na frente."; \
		exit 1; \
	fi
endef

help:
	@echo "First-time setup: nothing to do -- the LaTeX image is built automatically"
	@echo "the first time you build a monografia. That first run takes several"
	@echo "minutes; later runs reuse the image. To build (or rebuild) the image on demand:"
	@echo "  make docker-build               Build the texlive LaTeX image (default engine)"
	@echo "  make docker-build overleaf       Build the Overleaf-mirror LaTeX image"
	@echo ""
	@echo "Available monografias (TCC):"
	@for a in $(ALUNOS); do echo "  - $$a"; done
	@echo ""
	@echo "Commands (from the project root):"
	@echo "  make build-tcc ALUNO=<folder> [texlive|overleaf]   Build a monografia's PDF (alias: make pdf-tcc)"
	@echo "  make docx-tcc  ALUNO=<folder>   Export a monografia to DOCX (best-effort, see documentacao/index.org)"
	@echo "  make odt-tcc   ALUNO=<folder>   Export a monografia to ODT (best-effort, see documentacao/index.org)"
	@echo "  make all-tcc   [texlive|overleaf]   Build PDFs for every monografia"
	@echo "  make clean-tcc                  Remove build artifacts for every monografia"
	@echo ""
	@echo "Engine choice for the PDF build (texlive is the default):"
	@echo "  make build-tcc ALUNO=<folder> texlive    -> monografias/<folder>/main.pdf"
	@echo "  make build-tcc ALUNO=<folder> overleaf   -> monografias/<folder>/main-overleaf.pdf"
	@echo ""
	@echo "Or, from inside monografias/<folder>/ itself:"
	@echo "  make pdf [texlive|overleaf] | make docx | make odt | make clean"

# Build the LaTeX image used to compile every monografia.
# Usage: make docker-build [texlive|overleaf]  (texlive is the default)
docker-build:
	docker build -t $(BUILD_IMAGE) -f $(BUILD_DOCKERFILE) .

# Build a specific monografia's PDF using latexmk inside Docker.
# Usage: make build-tcc ALUNO=exemplo-aluno [texlive|overleaf]
build-tcc:
	$(check-aluno)
	@if ! docker image inspect $(BUILD_IMAGE) >/dev/null 2>&1; then \
		echo ""; \
		echo "LaTeX image '$(BUILD_IMAGE)' not found locally -- building it now."; \
		echo ">> This is a ONE-TIME setup: it downloads a full TeX Live"; \
		echo ">> distribution, so expect several minutes (and a few GB) of wait."; \
		echo ">> Every build after this one reuses the image and starts right away."; \
		echo ""; \
		$(MAKE) docker-build ENGINE=$(ENGINE); \
		echo ""; \
		echo ">> Image ready. Proceeding with the monografia build..."; \
		echo ""; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd):/workdir" -w /workdir/monografias/$(ALUNO) $(BUILD_IMAGE) latexmk -pdf -interaction=nonstopmode -jobname=main$(PDF_SUFFIX) main.tex
	@echo ">> Generated: monografias/$(ALUNO)/main$(PDF_SUFFIX).pdf (engine: $(ENGINE))"

# Alias so `make pdf-tcc ALUNO=...` reads the same as `make build-tcc ALUNO=...`
pdf-tcc: build-tcc

# Exportacao best-effort: o abnTeX2 usa macros/ambientes proprios (capa,
# folha de rosto, resumo, citacao longa etc.) que o leitor de LaTeX do
# Pandoc nao expande. Espere perder a parte pre-textual e formatacao no
# DOCX/ODT gerado -- o PDF continua sendo a saida confiavel para entrega.
docx-tcc:
	$(check-aluno)
	$(DOCKER_RUN) -v "$(shell pwd)/monografias/$(ALUNO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.docx --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"
	@echo ">> Generated: monografias/$(ALUNO)/main.docx (best-effort, ver documentacao/index.org)"

odt-tcc:
	$(check-aluno)
	$(DOCKER_RUN) -v "$(shell pwd)/monografias/$(ALUNO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.odt --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"
	@echo ">> Generated: monografias/$(ALUNO)/main.odt (best-effort, ver documentacao/index.org)"

# Build every monografia's PDF
# Usage: make all-tcc [texlive|overleaf]
all-tcc:
	@for a in $(ALUNOS); do \
		echo "Building $$a..."; \
		$(MAKE) build-tcc ALUNO=$$a ENGINE=$(ENGINE); \
	done

# Nota: main.pdf/main-overleaf.pdf (e main.docx/main.odt) NAO sao removidos
# aqui. Sao entregaveis versionados (veja o .gitignore, que abre excecao
# para monografias/**/*.pdf, e documentacao/index.org): apagar qualquer um
# deles deixaria um arquivo rastreado pelo git sumindo do diretorio de
# trabalho a cada `make clean-tcc`. Os quatro sao regerados por
# build-tcc/docx-tcc/odt-tcc, que sobrescrevem no lugar. O que sai daqui e
# so o entulho intermediario do LaTeX (.aux, .log, .fls, ...), que o
# .gitignore ja mantem fora do repo.
clean-one-tcc:
	$(check-aluno)
	rm -rf monografias/$(ALUNO)/*.aux monografias/$(ALUNO)/*.log monografias/$(ALUNO)/*.out monografias/$(ALUNO)/*.toc monografias/$(ALUNO)/*.lof monografias/$(ALUNO)/*.lot \
		monografias/$(ALUNO)/*.bbl monografias/$(ALUNO)/*.blg monografias/$(ALUNO)/*.fls monografias/$(ALUNO)/*.fdb_latexmk monografias/$(ALUNO)/*.synctex.gz \
		monografias/$(ALUNO)/*.pdfxref

# Remove build artifacts for every monografia
clean-tcc:
	@for a in $(ALUNOS); do \
		echo "Cleaning $$a..."; \
		$(MAKE) clean-one-tcc ALUNO=$$a; \
	done
