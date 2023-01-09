# ====================================================
# 1. Corrige caracteres especiais das variáveis texto
# 3. Exclui variáveis numéricas
# ====================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
options(scipen = 999)

acoes_planejamento = ler_acoes_planejamento("bancos/acoes_planejamento")

vars = c("PROGRAMA_DESC", "UO_DESC", "ACAO_DESC", "IAG_DESC", "ACAO_FINALIDADE", "PRODUTO",
         "UNID_MEDIDA_PRODUTO", "PUBLICO_ALVO")

vars = names(acoes_planejamento)[names(acoes_planejamento) %in% vars]

ind_varsTexto = which(names(acoes_planejamento) %in% vars)

acoes_planejamento  = acoes_planejamento[,(vars):= lapply(.SD,
                                                         function(x){ correcaoCaracteresEspeciais(x, caracteres)
                                                           }), .SDcols = ind_varsTexto]

vars_VL = names(acoes_planejamento)[grepl("^VL", names(acoes_planejamento))]

# Acredito que não preciso das variáveis valor
acoes_planejamento[, c(vars_VL, "SETOR_DE_GOVERNO"):=NULL]
write.csv2(acoes_planejamento, "data/acoes_planejamento.csv", row.names=F)
