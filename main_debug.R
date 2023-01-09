#=========================================================================================
#
# Arquivo feito para realizar execução sequenciada para debug dentro do Rstudio
#
#=========================================================================================





rm(list= ls()) #limpa todas as variáveis de ambiente




#====================== VOLUME 1 ======================#

source("config\\formataBancos.R", encoding = "UTF-8")
source("config/makefile/init.R", encoding = "UTF-8")
source("config/makefile/gera_dependencias_v1.R", encoding = "UTF-8")


#target data/programa_planejamento.csv
cat("Atualizando programa_planejamento.csv...")
source("config/ler_bancos/ler_acoes_planejamento.R", encoding = "UTF-8") 
source("config/ler_bancos/ler_programa_planejamento.R", encoding = "UTF-8")
source("R/programas_planejamento.R", encoding = "UTF-8")


# target data/valor_programa_por_territorio.csv:
cat("Atualizando valor_programa_por_territorio.csv...")
source("config/ler_bancos/ler_localizadores.R", encoding = "UTF-8") 
source("R/valor_programa_por_territorio.R", encoding = "UTF-8")  


#target data/valores_programa.csv: R/valor_programa.R bancos/BASE_QDD_*.xlsx config/ler_bancos_SISOR.R
cat("Atualizando valores_programa.csv...")
source("config/ler_bancos_SISOR.R", encoding = "UTF-8")
source("R/valor_programa.R", encoding = "UTF-8")


#target data/sumario_v1.csv: R/1_sumario_v1.R $(localizadores_Todos_planejamento) config/ler_bancos/ler_localizadores.R
cat("Atualizando sumario_v1.csv...")
source("config/ler_bancos/ler_localizadores.R", encoding = "UTF-8")
source("R/1_sumario_v1.R", encoding = "UTF-8")


#target pdf/1.volume1.pdf: $(DEPENDENCIAS_V1)
cat("- Gera logs/warningsV1.Rout")

source("Rnw/CodigosR/1.volume1.R", encoding = "UTF-8")

args <- c(1,1)
source("config/Rnw2Tex.R", encoding = "UTF-8")





#====================== VOLUME 2 GERAL ======================#


source("config\\formataBancos.R", encoding = "UTF-8")
source("config/makefile/init.R", encoding = "UTF-8")
source("config/makefile/gera_dependencias_v2_geral.R", encoding = "UTF-8")

#target data/programas_incluidos_excluidos.csv: R/programas_incluidos_excluidos.R $(programas_planejamento) $(acoes_planejamento) config/ler_bancos/ler_programa_incluido_excluido.R config/ler_bancos/ler_acoes_incluidas_excluidas.R
cat("Atualizando programas_incluidos_excluidos.csv...")
source("config/ler_bancos/ler_programa_incluido_excluido.R", encoding = "UTF-8")
source("config/ler_bancos/ler_acoes_incluidas_excluidas.R", encoding = "UTF-8")
source("R/programas_incluidos_excluidos.R", encoding = "UTF-8")


#target data/acoes_incluidas_excluidas.csv: R/acoes_incluidas_excluidas.R $(acoes_planejamento) config/ler_bancos/ler_acoes_incluidas_excluidas.R
cat("Atualizando acoes_incluidas_excluidas.csv...")
#verificar se precisa de novo
source("config/ler_bancos/ler_acoes_incluidas_excluidas.R", encoding = "UTF-8") 
source("R/acoes_incluidas_excluidas.R", encoding = "UTF-8")


#target data/sumario_v2.csv: R/1_sumario_v2.R $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R
cat("Atualizando sumario_v2.csv...")
source("config/ler_bancos/ler_acoes_planejamento.R", encoding = "UTF-8")
source("R/1_sumario_v2.R", encoding = "UTF-8")


#target data/programa_planejamento.csv: R/programas_planejamento.R $(programas_planejamento) $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R config/ler_bancos/ler_programa_planejamento.R
cat("Atualizando programa_planejamento.csv...")
source("config/ler_bancos/ler_acoes_planejamento.R", encoding = "UTF-8") 
source("config/ler_bancos/ler_programa_planejamento.R", encoding = "UTF-8")
source("R/programas_planejamento.R", encoding = "UTF-8")


#target data/indicadores_planejamento.csv: R/indicadores_planejamento.R $(indicadores_planejamento) config/ler_bancos/ler_indicadores_planejamento.R
cat("Atualizando indicadores_planejamento.csv...")
source("config/ler_bancos/ler_indicadores_planejamento.R", encoding = "UTF-8") 
source("R/indicadores_planejamento.R", encoding = "UTF-8") 

#target data/valores_programa.csv: R/valor_programa.R bancos/BASE_QDD_*.xlsx config/ler_bancos_SISOR.R
cat("Atualizando valores_programa.csv...")
source("config/ler_bancos_SISOR.R", encoding = "UTF-8")
source("R/valor_programa.R", encoding = "UTF-8")


#target data/acoes_planejamento.csv: R/acoes_planejamento.R $(acoes_planejamento) config/ler_bancos/ler_acoes_planejamento.R
cat("Atualizando acoes_planejamento.csv...")
source("config/ler_bancos/ler_acoes_planejamento.R", encoding = "UTF-8")
source("R/acoes_planejamento.R", encoding = "UTF-8")

#target data/acao_territorios.csv: R/acao_territorios.R $(localizadores_Todos_planejamento) config/ler_bancos/ler_localizadores.R
cat("Atualizando acao_territorios.csv...")
source("config/ler_bancos/ler_localizadores.R", encoding = "UTF-8")
source("R/acao_territorios.R", encoding = "UTF-8")



#target pdf/2.volume_geral.pdf: $(DEPENDENCIAS_V2_geral)
cat("- Gera logs/warningsV2.Rout")

source("Rnw/CodigosR/2.volume_geral.R", encoding = "UTF-8")

args <- c(2, "_geral")
source("config/Rnw2Tex.R", encoding = "UTF-8")










#====================== VOLUME 2 EsTRAT ======================#


source("config/makefile/gera_dependencias_v2_estrat.R", encoding = "UTF-8")








#====================== VOLUME 3 ======================#



source("config\\formataBancos.R", encoding = "UTF-8")
source("config/makefile/init.R", encoding = "UTF-8")
source("config/makefile/gera_dependencias_v3.R", encoding = "UTF-8")



source("R/acao_territorios.R", encoding = "UTF-8")

source("R/acoes_planejamento.R", encoding = "UTF-8")

source("R/indicadores_planejamento.R", encoding = "UTF-8")

source("R/programas_planejamento.R", encoding = "UTF-8")

source("R/1_sumario_v3.R", encoding = "UTF-8")

source("R/valor_programa.R", encoding = "UTF-8")

source("Rnw/CodigosR/3.volume3.R", encoding = "UTF-8")

args <- c(3, 3)
source("config/Rnw2Tex.R", encoding = "UTF-8")
