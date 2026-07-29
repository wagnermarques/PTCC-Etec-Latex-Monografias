.PHONY: build pdf docx odt clean clean-one all help docker-build

# Docker images
DOCKER_IMAGE_LATEX  = ruasdoipiranga-latex:latest
DOCKERFILE          = containers/Dockerfile
# Pinned by digest (was pandoc/core:latest as of 2026-06-13) for reproducible
# builds over time. To update deliberately: `docker pull pandoc/core:latest`,
# then replace the digest with the new `docker image inspect ... --format
# '{{.RepoDigests}}'` value.
DOCKER_IMAGE_PANDOC = pandoc/core@sha256:8d7467e8ee40b0365a344c3d41067d6d2349da52e9961e4229f331094806fb14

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

help:
	@echo "First-time setup:"
	@echo "  make docker-build               Build the LaTeX image (once, or after containers/Dockerfile changes)"
	@echo ""
	@echo "Available books:"
	@for l in $(LIVROS); do echo "  - $$l"; done
	@echo ""
	@echo "Commands (from the project root):"
	@echo "  make build LIVRO=<folder>       Build a book's PDF (alias: make pdf)"
	@echo "  make docx  LIVRO=<folder>       Export a book to DOCX"
	@echo "  make odt   LIVRO=<folder>       Export a book to ODT"
	@echo "  make all                        Build PDFs for every book"
	@echo "  make clean                      Remove build artifacts for every book"
	@echo ""
	@echo "Or, from inside livros/<folder>/ itself:"
	@echo "  make pdf | make docx | make odt | make clean"

# Build the LaTeX image used to compile every book
docker-build:
	docker build -t $(DOCKER_IMAGE_LATEX) -f $(DOCKERFILE) .

# Build a specific book's PDF using latexmk inside Docker
# Usage: make build LIVRO=ruas-do-ipiranga-e-historia-do-brasil
build:
	@if [ -z "$(LIVRO)" ]; then \
		echo "Error: Please specify the book folder using LIVRO=<folder_name>"; \
		exit 1; \
	fi
	@if ! docker image inspect $(DOCKER_IMAGE_LATEX) >/dev/null 2>&1; then \
		echo "LaTeX image '$(DOCKER_IMAGE_LATEX)' not found locally."; \
		echo ">> First-time setup: run 'make docker-build' before building."; \
		exit 1; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd):/workdir" -w /workdir/livros/$(LIVRO) $(DOCKER_IMAGE_LATEX) latexmk -pdf -interaction=nonstopmode main.tex
	@echo ">> Generated: livros/$(LIVRO)/main.pdf"

# Alias so `make pdf LIVRO=...` reads the same as the per-book `make pdf`
pdf: build

# Convert a book's LaTeX to DOCX (MS Word)
docx:
	@if [ -z "$(LIVRO)" ]; then \
		echo "Error: Please specify the book folder using LIVRO=<folder_name>"; \
		exit 1; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.docx --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"
	@echo ">> Generated: livros/$(LIVRO)/main.docx"

# Convert a book's LaTeX to ODT (LibreOffice)
odt:
	@if [ -z "$(LIVRO)" ]; then \
		echo "Error: Please specify the book folder using LIVRO=<folder_name>"; \
		exit 1; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.odt --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"
	@echo ">> Generated: livros/$(LIVRO)/main.odt"

# Build every book's PDF
all:
	@for l in $(LIVROS); do \
		echo "Building $$l..."; \
		$(MAKE) build LIVRO=$$l; \
	done

# Remove build artifacts for a single book
# Usage: make clean-one LIVRO=ruas-do-ipiranga-e-historia-do-brasil
#
# Note: main.docx/main.odt are NOT removed here -- they're versioned
# deliverables for readers who don't use LaTeX (see documentacao/index.org),
# not throwaway build artifacts like the PDF. Regenerate them with
# `make docx`/`make odt`, which overwrite in place.
clean-one:
	@if [ -z "$(LIVRO)" ]; then \
		echo "Error: Please specify the book folder using LIVRO=<folder_name>"; \
		exit 1; \
	fi
	rm -rf livros/$(LIVRO)/*.aux livros/$(LIVRO)/*.log livros/$(LIVRO)/*.out livros/$(LIVRO)/*.toc livros/$(LIVRO)/*.lof livros/$(LIVRO)/*.lot \
		livros/$(LIVRO)/*.bbl livros/$(LIVRO)/*.blg livros/$(LIVRO)/*.fls livros/$(LIVRO)/*.fdb_latexmk livros/$(LIVRO)/*.synctex.gz \
		livros/$(LIVRO)/main.pdf

# Remove build artifacts for every book
clean:
	@for l in $(LIVROS); do \
		echo "Cleaning $$l..."; \
		$(MAKE) clean-one LIVRO=$$l; \
	done
