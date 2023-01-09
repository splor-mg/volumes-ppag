# ===========================================================================
# 1. Testa banco de acoes_localizadores com localizadores_Todos_planejamento
# 2. Cria linha de TOTAL por Ação
# 3. Limpa o banco retirando linhas que por território só contêm zero
# 4. Corrige caracteres especiais das variáveis texto
# 3. Formata variáveis numéricas
# ===========================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("testes/testes.R", encoding = "UTF-8")
source("config/helper_ler_bancos.R", encoding = "UTF-8")
options(scipen = 999)

localizadores_planejamento = ler_localizadores("bancos/localizadores_Todos_planejamento")

# test_acoes_localizadores("bancos/acoes_planejamento", localizadores_planejamento)

vars_VL = names(localizadores_planejamento)[grepl("^VL.+", names(localizadores_planejamento))]
index_VL = which(grepl("^VL.+", names(localizadores_planejamento)))
anos = sort(unique(as.numeric(gsub("^VL.+_(\\d{4})", "\\1", vars_VL))))
chave = c("AREA_TEMATICA_COD", "PROGRAMA_COD", "UO_COD", "ACAO_COD", "REGIAO_COD", "REGIAO_DESC")

# ==============================================================
# Calcula o valor total dos territórios para cada Ação e UO
localizadores_totais = localizadores_planejamento[, lapply(.SD, function(x) sum(x, na.rm=T)),
                                                  by=list(AREA_TEMATICA_COD, PROGRAMA_COD, UO_COD, ACAO_COD),
                                                  .SDcols = index_VL]
localizadores_totais[, c("REGIAO_COD", "REGIAO_DESC"):= list(100, "ZZ.TOTAL")]
# ==============================================================

localizadores_planejamento = localizadores_planejamento[, lapply(.SD, function(x) sum(x, na.rm=T)),
                                                        by=chave,
                                                        .SDcols = index_VL]

localizadores_planejamento = rbind(localizadores_planejamento, localizadores_totais)

setcolorder(localizadores_planejamento, 
            c("AREA_TEMATICA_COD", "PROGRAMA_COD", "UO_COD", "ACAO_COD", "REGIAO_COD", "REGIAO_DESC",
              unlist(lapply(anos, function(x) paste0(c("VL_PREVISAO.FISICA_", "VL_PREVISAO.ORCAMENTARIA_"), x)))))

# Retira linhas que só contém zero
localizadores_planejamento[, SOMA:=apply(.SD,1, function(x) sum(abs(x))), 
                           .SDcols=which(grepl("^VL.+", names(localizadores_planejamento)))]

localizadores_planejamento = localizadores_planejamento[SOMA>0, ]
localizadores_planejamento[, SOMA:=NULL]

# Formata os números de acordo com formatarNum
localizadores_planejamento = localizadores_planejamento[, lapply(.SD, formatarNum),
                                                        by=chave,
                                                        .SDcols = which(names(localizadores_planejamento) %in% vars_VL)]

localizadores_planejamento[, REGIAO_DESC := correcaoCaracteresEspeciais(REGIAO_DESC, caracteres, is_maiscula=F)]
localizadores_planejamento = localizadores_planejamento[order(AREA_TEMATICA_COD, PROGRAMA_COD, UO_COD, ACAO_COD, 
                                                              removeAcentos(REGIAO_DESC))]

localizadores_planejamento[REGIAO_DESC=="ZZ.TOTAL", REGIAO_DESC:="TOTAL"]

write.csv2(localizadores_planejamento, "data/acao_territorios.csv", row.names=F)
