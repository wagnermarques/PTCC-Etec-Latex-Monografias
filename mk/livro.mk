# Snippet compartilhado incluido pelo Makefile de uma linha de cada livro
# (livros/<nome-do-livro>/Makefile), para permitir `make pdf`, `make docx`,
# `make odt` e `make clean` executados de dentro da propria pasta do livro.
# Todo o trabalho real continua no Makefile raiz -- isso so descobre o nome
# do livro a partir do diretorio atual e delega para la.

LIVRO := $(notdir $(CURDIR))
ROOT  := $(CURDIR)/../..

.PHONY: pdf docx odt clean help

pdf:
	$(MAKE) -C $(ROOT) build LIVRO=$(LIVRO)

docx:
	$(MAKE) -C $(ROOT) docx LIVRO=$(LIVRO) $(if $(TITLE),TITLE="$(TITLE)") $(if $(AUTHOR),AUTHOR="$(AUTHOR)")

odt:
	$(MAKE) -C $(ROOT) odt LIVRO=$(LIVRO) $(if $(TITLE),TITLE="$(TITLE)") $(if $(AUTHOR),AUTHOR="$(AUTHOR)")

clean:
	$(MAKE) -C $(ROOT) clean-one LIVRO=$(LIVRO)

help:
	@echo "Comandos disponiveis para o livro '$(LIVRO)':"
	@echo "  make pdf     Gera o PDF deste livro"
	@echo "  make docx    Gera o DOCX deste livro"
	@echo "  make odt     Gera o ODT deste livro"
	@echo "  make clean   Remove os artefatos gerados deste livro"
