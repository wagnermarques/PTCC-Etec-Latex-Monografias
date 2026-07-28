.PHONY: build docx odt clean all help docker-build

# Docker images
DOCKER_IMAGE_LATEX  = ruasdoipiranga-latex:latest
DOCKERFILE          = containers/Dockerfile
DOCKER_IMAGE_PANDOC = pandoc/core:latest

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
	@echo "Commands:"
	@echo "  make build LIVRO=<folder>       Build a book's PDF"
	@echo "  make docx  LIVRO=<folder>       Export a book to DOCX"
	@echo "  make odt   LIVRO=<folder>       Export a book to ODT"
	@echo "  make all                        Build PDFs for every book"
	@echo "  make clean                      Remove build artifacts for every book"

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
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/workdir" -w /workdir $(DOCKER_IMAGE_LATEX) latexmk -pdf -interaction=nonstopmode main.tex
	@echo ">> Generated: livros/$(LIVRO)/main.pdf"

# Convert a book's LaTeX to DOCX (MS Word)
docx:
	@if [ -z "$(LIVRO)" ]; then \
		echo "Error: Please specify the book folder using LIVRO=<folder_name>"; \
		exit 1; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.docx --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"

# Convert a book's LaTeX to ODT (LibreOffice)
odt:
	@if [ -z "$(LIVRO)" ]; then \
		echo "Error: Please specify the book folder using LIVRO=<folder_name>"; \
		exit 1; \
	fi
	$(DOCKER_RUN) -v "$(shell pwd)/livros/$(LIVRO):/data" $(DOCKER_IMAGE_PANDOC) -s main.tex -o main.odt --citeproc --bibliography=references.bib --toc -M title="$(TITLE)" -M author="$(AUTHOR)"

# Build every book's PDF
all:
	@for l in $(LIVROS); do \
		echo "Building $$l..."; \
		$(MAKE) build LIVRO=$$l; \
	done

# Remove build artifacts for every book
clean:
	@for l in $(LIVROS); do \
		echo "Cleaning $$l..."; \
		rm -rf livros/$$l/*.aux livros/$$l/*.log livros/$$l/*.out livros/$$l/*.toc livros/$$l/*.lof livros/$$l/*.lot \
			livros/$$l/*.bbl livros/$$l/*.blg livros/$$l/*.fls livros/$$l/*.fdb_latexmk livros/$$l/*.synctex.gz \
			livros/$$l/*.docx livros/$$l/*.odt livros/$$l/main.pdf; \
	done
