# Snippet compartilhado que permite escolher o engine/imagem de compilacao
# do PDF como se fosse uma flag: `make pdf overleaf` ou `make pdf texlive`,
# em vez de `make pdf ENGINE=overleaf`. Incluido tanto pelo Makefile raiz
# quanto por mk/livro.mk (livro.mk repassa ENGINE explicitamente ao
# sub-make, ja que "overleaf"/"texlive" digitados dentro da pasta do livro
# nao chegam automaticamente ao Makefile raiz).
#
# Truque padrao do Make: "overleaf"/"texlive" viram metas fantasma (sem
# receita real) para que o Make aceite a palavra extra na linha de comando
# sem reclamar de "No rule to make target". $(MAKECMDGOALS) e entao usado
# para descobrir qual das duas foi digitada.
ENGINE ?= texlive

ifneq (,$(filter overleaf,$(MAKECMDGOALS)))
ENGINE := overleaf
endif
ifneq (,$(filter texlive,$(MAKECMDGOALS)))
ENGINE := texlive
endif

.PHONY: overleaf texlive
overleaf texlive: ; @:
