# Snippet compartilhado incluido pelo Makefile de uma linha de cada livro
# (livros/<nome-do-livro>/Makefile), para permitir `make pdf`, `make docx`,
# `make odt` e `make clean` executados de dentro da propria pasta do livro.
# Todo o trabalho real continua no Makefile raiz -- isso so descobre o nome
# do livro a partir do diretorio atual e delega para la.

include ../../mk/engine.mk

LIVRO := $(notdir $(CURDIR))
ROOT  := $(CURDIR)/../..

.PHONY: pdf docx odt clean help

# ENGINE (texlive, o padrao, ou overleaf) e resolvido aqui a partir da
# palavra extra digitada (`make pdf overleaf`) e repassado explicitamente
# ao sub-make, que roda em outro processo e nao "ve" essa palavra sozinho.
pdf:
	$(MAKE) -C $(ROOT) build LIVRO=$(LIVRO) ENGINE=$(ENGINE)

docx:
	$(MAKE) -C $(ROOT) docx LIVRO=$(LIVRO) $(if $(TITLE),TITLE="$(TITLE)") $(if $(AUTHOR),AUTHOR="$(AUTHOR)")

odt:
	$(MAKE) -C $(ROOT) odt LIVRO=$(LIVRO) $(if $(TITLE),TITLE="$(TITLE)") $(if $(AUTHOR),AUTHOR="$(AUTHOR)")

clean:
	$(MAKE) -C $(ROOT) clean-one LIVRO=$(LIVRO)

help:
	@echo "Comandos disponiveis para o livro '$(LIVRO)':"
	@echo "  make pdf              Gera o PDF deste livro (engine: texlive, padrao) -> main.pdf"
	@echo "  make pdf overleaf     Gera o PDF com a imagem espelho do Overleaf -> main-overleaf.pdf"
	@echo "  make docx             Gera o DOCX deste livro"
	@echo "  make odt              Gera o ODT deste livro"
	@echo "  make clean            Remove os artefatos gerados deste livro"
	@echo ""
	@echo "Na primeira vez que voce gera o PDF com um engine, a imagem Docker"
	@echo "correspondente e construida automaticamente: essa execucao demora"
	@echo "alguns minutos. Das proximas vezes a imagem ja existe e o build comeca"
	@echo "na hora."
