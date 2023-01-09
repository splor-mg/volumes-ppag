# ==========================================================
# Organiza sumário do volume 2, ordenando os quadros por
# Território e Eixo
# ==========================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")

localizadores_planejamento = ler_localizadores("bancos/localizadores_Todos_planejamento")

localizadores_planejamento[!AREA_TEMATICA_COD %in% c(1, 5, 2, 3, 4), AREA_TEMATICA_DESC:= "Z Demais Programas"]

localizadores_planejamento[REGIAO_DESC=="Multiterritorial", REGIAO_DESC:="Z Multiterritorial"]

sumario = localizadores_planejamento[, VL_FINANCEIRO:=lapply(.SD, function(x) sum(x, na.rm=T)), 
                                     by=list(AREA_TEMATICA_COD, AREA_TEMATICA_DESC, REGIAO_COD, REGIAO_DESC, PROGRAMA_COD),
                                     .SDcol = which(grepl("VL_PREVISAO\\.ORCAMENTARIA_\\d{4}", names(localizadores_planejamento)))]

sumario = sumario[VL_FINANCEIRO>0, ]

sumario = sumario[, list(freq=.N),
                  by=list(AREA_TEMATICA_COD, AREA_TEMATICA_DESC, REGIAO_COD, REGIAO_DESC, PROGRAMA_COD)]

sumario[!grepl("^Z.+", AREA_TEMATICA_DESC), AREA_TEMATICA_DESC:= paste("ÁREA TEMÁTICA", toupper(AREA_TEMATICA_DESC))]
sumario = sumario[order(REGIAO_DESC, AREA_TEMATICA_DESC)]

sumario[grepl("^Z.+", AREA_TEMATICA_DESC), AREA_TEMATICA_DESC:= toupper(gsub("^Z (.+)", "\\1", AREA_TEMATICA_DESC))]
sumario[grepl("^Z.+", REGIAO_DESC), REGIAO_DESC:= gsub("^Z (.+)", "\\1", REGIAO_DESC)]

sumario[, freq:=NULL]

sumario[, REGIAO_DESC := correcaoCaracteresEspeciais(REGIAO_DESC, caracteres)]

write.csv2(sumario, "data/sumario_v1.csv", row.names = F)

