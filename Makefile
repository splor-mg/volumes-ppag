# É possível criar 'targets' que não correspondem exatamente a um arquivo na pasta,
# denominados 'phony targets'.
# A declação a seguir evita conflito caso existam arquivos com estes nomes na pasta.
.PHONY: help v1 v2 volumes

include config.mk

# PHONY TARGETS -----------------------------------------------------

help:
	@grep -E '^[a-zA-Z_0-9]+:.*?## .*$$' Makefile | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-10s\033[0m %s\n", $$1, $$2}'

volumes: v1 v2 ## Gera volumes 1, 2 e 3

v1: pdf/3.volume3.pdf ## Gera volume 1

v2: pdf/2.volume_geral.pdf ## Gera volume 2



clean: ## Limpa pasta Rnw ou a pasta raiz, colocando .pdf dos volumes em pdf/, demais pdfs em pdf/layouts e arquivos auxiliares do latex em pdf/aux-files
	@Rscript $(VERBOSE) config/limpaDir.R

format: ## Limpa formatos e salva arquivos .xls em .xlsx e aplica correção de caracteres especiais em .txt
	@python3 utils/read_html_sisor.py
	@python3 utils/read_txt_sigplan.py
	@python3 utils/copy_xslx_apoio.py
	@python3 utils/unicode_replace.py
	@Rscript $(VERBOSE) --encoding=utf-8 config/formataBancos.R

rm: ## Exclui arquivos de dir=data ou dir=logs
	@Rscript $(VERBOSE) config/removeArquivos.R $(dir)

sumarios: data/sumario_v1.csv data/sumario_v2.csv data/sumario_v3.csv

docker:
	@if [ TRUE ]; then \
		$(DOCKER_RUN_CMD); \
	fi

rstudio: ## Inicia sessão do Rstudio em http://localhost:8787/ (usuário: rstudio, senha: splor)
	@docker exec -d -e PASSWORD=splor volumes-ppag /init

check:
	python3 -m pytest

#-------------------------------------------------------------------
# Operações da linha de comando
# '2>' redireciona qualquer mensagem de erro da operação à esquerda
# para o arquivo à direita, sobrescrevendo o arquivo (se existente)
# '2>>' redireciona qualquer mensagem de erro da operação à esquerda
# para o arquivo à direita, adicionando o texto ao final de um arquivo (se existente)
# '>&-' evita a exibição de output de uma operação na tela

#--------------------------------------------------------------------
# TARGETS
pdf/2.volume_geral.pdf: $(DEPENDENCIAS_V2_geral)
	@echo "- Gera logs/warningsV2.Rout"
	@touch  logs/warningsV_geral.Rout
	@Rscript $(VERBOSE) --encoding=utf-8 Rnw/CodigosR/2.volume_geral.R 2> logs/warningsVgeral.Rout >&-
	@Rscript $(VERBOSE) config/Rnw2Tex.R 2 _geral

pdf/3.volume3.pdf: $(DEPENDENCIAS_V3)
	@echo "- Gera logs/warningsV3.Rout"
	@touch  logs/warningsV3.Rout
	@Rscript $(VERBOSE) --encoding=utf-8 Rnw/CodigosR/3.volume3.R 2> logs/warningsV3.Rout >&-
	@Rscript $(VERBOSE) config/Rnw2Tex.R 3 3

#-------------------------------------------------------------------
# 'Automatic variables' no makefile
# O marcador '$<' é substituído pelo nome da primeira dependencia

data/sumario_v1.csv: R/1_sumario_v1.R $(localizadores_todos_planejamento) config/ler_bancos/ler_localizadores.R
	@echo "Atualizando sumario_v1.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/sumario_v2.csv: R/1_sumario_v2.R $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R
	@echo "Atualizando sumario_v2.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/sumario_v3.csv: R/1_sumario_v3.R $(programas_planejamento) config/ler_bancos/ler_programa_planejamento.R
	@echo "Atualizando sumario_v3.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/acao_territorios.csv: R/acao_territorios.R $(localizadores_todos_planejamento) config/ler_bancos/ler_localizadores.R
	@echo "Atualizando acao_territorios.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/acoes_incluidas_excluidas.csv: R/acoes_incluidas_excluidas.R $(acoes_planejamento) config/ler_bancos/ler_acoes_incluidas_excluidas.R
	@echo "Atualizando acoes_incluidas_excluidas.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/acoes_planejamento.csv: R/acoes_planejamento.R $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R
	@echo "Atualizando acoes_planejamento.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/indicadores_planejamento.csv: R/indicadores_planejamento.R $(indicadores_planejamento) config/ler_bancos/ler_indicadores_planejamento.R
	@echo "Atualizando indicadores_planejamento.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/programas_incluidos_excluidos.csv: R/programas_incluidos_excluidos.R $(programas_planejamento) $(acoes_planejamento) config/ler_bancos/ler_programa_incluido_excluido.R config/ler_bancos/ler_acoes_incluidas_excluidas.R
	@echo "Atualizando programas_incluidos_excluidos.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/programa_planejamento.csv: R/programas_planejamento.R $(programas_planejamento) $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R config/ler_bancos/ler_programa_planejamento.R
	@echo "Atualizando programa_planejamento.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/valores_programa.csv: R/valor_programa.R bancos/BASE_QDD_*.xlsx config/ler_bancos_SISOR.R
	@echo "Atualizando valores_programa.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout

data/valor_programa_por_territorio.csv: R/valor_programa_por_territorio.R $(localizadores_todos_planejamento) config/ler_bancos/ler_localizadores.R
	@echo "Atualizando valor_programa_por_territorio.csv..."
	@Rscript $(VERBOSE) --encoding=utf-8 $< 2>> logs/log.Rout


test: ## Atualiza os testes de consistência
	@echo "Atualizando testes..."
	@Rscript $(VERBOSE) --verbose tests/test.R 2> logs/log.Rout
