
# É possível criar 'targets' que não correspondem exatamente a um arquivo na pasta,
# denominados 'phony targets'.
# A declação a seguir evita conflito caso existam arquivos com estes nomes na pasta.
.PHONY: help v1 v2 v3 volumes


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


# PHONY TARGETS -----------------------------------------------------

help:
	@grep -E '^[a-zA-Z_0-9]+:.*?## .*$$' Makefile | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-10s\033[0m %s\n", $$1, $$2}'

volumes: v1 v2 v3 ## Gera volumes 1, 2 e 3

v1: pdf/1.volume1.pdf ## Cria volume 1

v2_geral: pdf/2.volume_geral.pdf ## Gera volume geral

v2_estrat: pdf/2.volume_estrat.pdf ## Gera volume estrategico

v3: pdf/3.volume3.pdf ## Gera volume 3

clean: ## Limpa pasta Rnw ou a pasta raiz, colocando .pdf dos volumes em pdf/, demais pdfs em pdf/layouts e arquivos auxiliares do latex em pdf/aux-files
	@Rscript config/limpaDir.R

format: ## Limpa formatos e salva arquivos .xls em .xlsx e aplica correção de caracteres especiais em .txt
	@Rscript --encoding=utf-8 config/formataBancos.R

rm: ## Exclui arquivos de dir=data ou dir=logs
	@Rscript config/removeArquivos.R $(dir)

sumarios: data/sumario_v1.csv data/sumario_v2.csv data/sumario_v3.csv

#-------------------------------------------------------------------
# Operações da linha de comando
# '2>' redireciona qualquer mensagem de erro da operação à esquerda
# para o arquivo à direita, sobrescrevendo o arquivo (se existente)
# '2>>' redireciona qualquer mensagem de erro da operação à esquerda
# para o arquivo à direita, adicionando o texto ao final de um arquivo (se existente)
# '>&-' evita a exibição de output de uma operação na tela

#--------------------------------------------------------------------
# TARGETS
pdf/1.volume1.pdf: $(DEPENDENCIAS_V1)
	@echo "- Gera logs/warningsV1.Rout"
	@Rscript --encoding=utf-8 Rnw/CodigosR/1.volume1.R 2> logs/warningsV1.Rout >&-
	@Rscript config/Rnw2Tex.R 1 1

pdf/2.volume_geral.pdf: $(DEPENDENCIAS_V2_geral)
	@echo "- Gera logs/warningsV2.Rout"
	@Rscript --encoding=utf-8 Rnw/CodigosR/2.volume_geral.R 2> logs/warningsVgeral.Rout >&-
	@Rscript config/Rnw2Tex.R 2 _geral

pdf/2.volume_estrat.pdf: $(DEPENDENCIAS_V2_estrat)
	@echo "- Gera logs/warningsV2.Rout"
	@Rscript --encoding=utf-8 Rnw/CodigosR/2.volume_estrat.R 2> logs/warningsVestrat.Rout >&-
	@Rscript config/Rnw2Tex.R 2 _estrat

pdf/3.volume3.pdf: $(DEPENDENCIAS_V3)
	@echo "- Gera logs/warningsV3.Rout"
	@Rscript --encoding=utf-8 Rnw/CodigosR/3.volume3.R 2> logs/warningsV3.Rout >&-
	@Rscript config/Rnw2Tex.R 3 3

#-------------------------------------------------------------------
# 'Automatic variables' no makefile
# O marcador '$<' é substituído pelo nome da primeira dependencia

data/sumario_v1.csv: R/1_sumario_v1.R $(localizadores_Todos_planejamento) config/ler_bancos/ler_localizadores.R
	@echo "Atualizando sumario_v1.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/sumario_v2.csv: R/1_sumario_v2.R $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R
	@echo "Atualizando sumario_v2.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/sumario_v3.csv: R/1_sumario_v3.R $(programas_planejamento) config/ler_bancos/ler_programa_planejamento.R
	@echo "Atualizando sumario_v3.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/acao_territorios.csv: R/acao_territorios.R $(localizadores_Todos_planejamento) config/ler_bancos/ler_localizadores.R
	@echo "Atualizando acao_territorios.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/acoes_incluidas_excluidas.csv: R/acoes_incluidas_excluidas.R $(acoes_planejamento) config/ler_bancos/ler_acoes_incluidas_excluidas.R
	@echo "Atualizando acoes_incluidas_excluidas.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/acoes_planejamento.csv: R/acoes_planejamento.R $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R
	@echo "Atualizando acoes_planejamento.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/indicadores_planejamento.csv: R/indicadores_planejamento.R $(indicadores_planejamento) config/ler_bancos/ler_indicadores_planejamento.R
	@echo "Atualizando indicadores_planejamento.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/programas_incluidos_excluidos.csv: R/programas_incluidos_excluidos.R $(programas_planejamento) $(acoes_planejamento) config/ler_bancos/ler_programa_incluido_excluido.R config/ler_bancos/ler_acoes_incluidas_excluidas.R
	@echo "Atualizando programas_incluidos_excluidos.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/programa_planejamento.csv: R/programas_planejamento.R $(programas_planejamento) $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R config/ler_bancos/ler_programa_planejamento.R
	@echo "Atualizando programa_planejamento.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/valores_programa.csv: R/valor_programa.R bancos/BASE_QDD_*.xlsx config/ler_bancos_SISOR.R
	@echo "Atualizando valores_programa.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout

data/valor_programa_por_territorio.csv: R/valor_programa_por_territorio.R $(localizadores_Todos_planejamento) config/ler_bancos/ler_localizadores.R
	@echo "Atualizando valor_programa_por_territorio.csv..."
	@Rscript --encoding=utf-8 $< 2>> logs/log.Rout


test: ## Atualiza os testes de consistência
	@echo "Atualizando testes..."
	@Rscript --verbose tests/test.R 2> logs/log.Rout
