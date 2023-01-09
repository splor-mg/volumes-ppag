# ===================================================================
# 1. Corrige variáveis texto para a presença de caracteres especiais
# 2. Altera INDICE_REF para Em apuração em casos específicos
# 3. Formata variáveis numéricas
# ===================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("config/helper_ler_bancos.R", encoding = "UTF-8")
options(scipen = 999)

indicadores_planejamento = ler_indicadores_planejamento("bancos/indicadores_planejamento")

vars = c("PROGRAMA_DESC", "INDICADOR", "UNID_MEDIDA")

vars = names(indicadores_planejamento)[names(indicadores_planejamento) %in% vars]

ind_varsTexto = which(names(indicadores_planejamento) %in% vars)

indicadores_planejamento  = indicadores_planejamento[,
                                                     (vars):= lapply(.SD, 
                                                                     function(x){ correcaoCaracteresEspeciais(x, caracteres)
                                                                       }), .SDcols = ind_varsTexto]

indicadores_planejamento[, INDICE_REF:=formatarNum(INDICE_REF)]
indicadores_planejamento[is.na(INDICE_REF) & IS_APURACAO=="True", INDICE_REF:= "Em apuração"]

vars_VL = names(indicadores_planejamento)[grepl("^VL", names(indicadores_planejamento))]
ind_vars_VL = which(names(indicadores_planejamento) %in% vars_VL)

indicadores_planejamento  = indicadores_planejamento[, (vars_VL):= lapply(.SD, formatarNum), .SDcols = ind_vars_VL]
indicadores_planejamento[is.na(indicadores_planejamento)] = "Em Apuração"

indicadores_planejamento = indicadores_planejamento[order(PROGRAMA_COD, removeAcentos(INDICADOR))]

write.csv2(indicadores_planejamento, "data/indicadores_planejamento.csv", row.names=F)
