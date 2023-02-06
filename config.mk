# Para criar uma variável e atribuir valor a ela, utiliza-se a sintaxe VAR := $(valor)
# Posteriormente, acessa-se o valor desta variável por $(VAR).

#--------------------------------------------------------------------
# Gera dependências para os volumes

INIT := $(shell Rscript config/makefile/init.R)
DEPENDENCIAS_V1 := $(shell Rscript config/makefile/gera_dependencias_v1.R 2> logs/log.Rout)
DEPENDENCIAS_V2_estrat := $(shell Rscript config/makefile/gera_dependencias_v2_estrat.R 2> logs/log.Rout)
DEPENDENCIAS_V2_geral := $(shell Rscript config/makefile/gera_dependencias_v2_geral.R 2> logs/log.Rout)
DEPENDENCIAS_V3 := $(shell Rscript config/makefile/gera_dependencias_v3.R 2> logs/log.Rout)

localizadores_Todos_planejamento := $(shell Rscript config/makefile/ultimo_banco_mod.R bancos/localizadores_Todos_planejamento)
acoes_planejamento := $(shell Rscript config/makefile/ultimo_banco_mod.R bancos/acoes_planejamento)
programas_planejamento := $(shell Rscript config/makefile/ultimo_banco_mod.R bancos/programas_planejamento)
indicadores_planejamento := $(shell Rscript config/makefile/ultimo_banco_mod.R bancos/indicadores_planejamento)

# variaveis utilizadas pelo target make docker
# vide https://github.com/splor-mg/volumes-loa/issues/24
DOCKER_SRC_DIR := $(CURDIR)
WINPTY := ''

ifeq ($(shell uname), Darwin)
# default works
else ifeq ($(shell uname), Linux)
# default works
else ifeq ($(shell uname | head -c 5) , MINGW)
# git bash needs prefixing with winpty
	WINPTY := 'winpty '
else
# for cmd and powershell
	DOCKER_SRC_DIR := "c:$(DOCKER_SRC_DIR)"
endif

DOCKER_RUN_CMD = $(shell echo $(WINPTY) docker run --rm -ti -p 8787:8787 --mount type=bind,source=$(DOCKER_SRC_DIR),target=/home/rstudio --name volumes-ppag fjuniorr/volumes:ploa2023)