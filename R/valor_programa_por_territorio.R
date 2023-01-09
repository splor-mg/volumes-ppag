# ===========================================================================
# 1. Corrige caracteres especiais das variáveis texto
# 2. Formata variáveis numéricas
# ===========================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
options(scipen = 999)

localizadores_planejamento = ler_localizadores("bancos/localizadores_Todos_planejamento")


vars_VL = names(localizadores_planejamento)[grepl("^VL_PREVISAO\\.ORCAMENTARIA.+", names(localizadores_planejamento))]
index_VL = which(grepl("^VL_PREVISAO\\.ORCAMENTARIA.+", names(localizadores_planejamento)))
anos = sort(unique(as.numeric(gsub("^VL.+_(\\d{4})", "\\1", vars_VL))))

chave = c("AREA_TEMATICA_COD", "PROGRAMA_COD", "REGIAO_COD", "REGIAO_DESC")

localizadores_planejamento = localizadores_planejamento[, lapply(.SD, function(x) sum(x, na.rm=T)),
                                                        by=chave,
                                                        .SDcols = index_VL]

# Formata os números de acordo com formatarNum
localizadores_planejamento = localizadores_planejamento[, lapply(.SD, formatarNum),
                                                        by=chave,
                                                        .SDcols = which(names(localizadores_planejamento) %in% vars_VL)]

localizadores_planejamento[, REGIAO_DESC := correcaoCaracteresEspeciais(REGIAO_DESC, caracteres)]
localizadores_planejamento = localizadores_planejamento[order(AREA_TEMATICA_COD, PROGRAMA_COD, REGIAO_COD)]

write.csv2(localizadores_planejamento, "data/valor_programa_por_REGIAO.csv", row.names=F)
write(anos, "config/suporte/anos.txt")
