# Snippet compartilhado incluido pelo Makefile de uma linha de cada aluno
# (monografias/<aluno>/Makefile), para permitir `make pdf`, `make docx`,
# `make odt` e `make clean` executados de dentro da propria pasta da
# monografia. Todo o trabalho real continua no Makefile raiz -- isso so
# descobre o nome do aluno a partir do diretorio atual e delega para la.
# Espelha mk/livro.mk (mesmo raciocinio, ver os comentarios daquele
# arquivo), so que para os alvos -tcc do Makefile raiz.

include ../../mk/engine.mk

ALUNO := $(notdir $(CURDIR))
ROOT  := $(CURDIR)/../..

.PHONY: pdf docx odt clean help

pdf:
	$(MAKE) -C $(ROOT) build-tcc ALUNO=$(ALUNO) ENGINE=$(ENGINE)

docx:
	$(MAKE) -C $(ROOT) docx-tcc ALUNO=$(ALUNO) $(if $(TITLE),TITLE="$(TITLE)") $(if $(AUTHOR),AUTHOR="$(AUTHOR)")

odt:
	$(MAKE) -C $(ROOT) odt-tcc ALUNO=$(ALUNO) $(if $(TITLE),TITLE="$(TITLE)") $(if $(AUTHOR),AUTHOR="$(AUTHOR)")

clean:
	$(MAKE) -C $(ROOT) clean-one-tcc ALUNO=$(ALUNO)

help:
	@echo "Comandos disponiveis para a monografia de '$(ALUNO)':"
	@echo "  make pdf              Gera o PDF desta monografia (engine: texlive, padrao) -> main.pdf"
	@echo "  make pdf overleaf     Gera o PDF com a imagem espelho do Overleaf -> main-overleaf.pdf"
	@echo "  make docx             Gera o DOCX desta monografia (melhor esforco, ver documentacao/index.org)"
	@echo "  make odt              Gera o ODT desta monografia (melhor esforco, ver documentacao/index.org)"
	@echo "  make clean            Remove os artefatos gerados desta monografia"
	@echo ""
	@echo "Na primeira vez que voce gera o PDF com um engine, a imagem Docker"
	@echo "correspondente e construida automaticamente: essa execucao demora"
	@echo "alguns minutos. Das proximas vezes a imagem ja existe e o build comeca"
	@echo "na hora."
