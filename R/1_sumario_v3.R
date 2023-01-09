# ==========================================================
# Organiza sumário do volume 3, ordenando os quadros pela
# nome do Eixo e código do Programa
# ==========================================================
source("config/funcoes.R", encoding = "UTF-8")
source("config/ler_bancos/ler_programa_planejamento.R", encoding = "UTF-8")

programa_planejamento = ler_programa_planejamento("bancos/programas_planejamento")

sumario = programa_planejamento[
  , list(freq = .N), 
  by=list(AREA_TEMATICA_COD, AREA_TEMATICA_DESC,PROGRAMA_COD, PROGRAMA_DESC)]

sumario = sumario[order(AREA_TEMATICA_DESC, PROGRAMA_COD)]

sumario[, freq:=NULL]

write.csv2(sumario, "data/sumario_v3.csv", row.names = F)




