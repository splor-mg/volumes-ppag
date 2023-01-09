# ====================================================
# 1. Corrige caracteres especiais das variáveis texto
# 3. Exclui variáveis numéricas
# ====================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
options(scipen = 999)

acoes_planejamento = ler_acoes_incluidas_excluidas("bancos/acoes_planejamento")

vars = c("IS_EXC_LOG_PROGRAMA", "IS_PROGRAMAS_NOVOS", "ACAO_DESC", "IS_EXC_LOG_ACAO", 
         "UO_DESC", "JUSTIFICATIVA", "FINALIDADE")

vars = names(acoes_planejamento)[names(acoes_planejamento) %in% vars]

ind_varsTexto = which(names(acoes_planejamento) %in% vars)


acoes_planejamento  = acoes_planejamento[,(vars):= lapply(.SD,
                                                          function(x){ correcaoCaracteresEspeciais(x, caracteres)
                                                          }), .SDcols = ind_varsTexto]

acoes_planejamento = acoes_planejamento[!(IS_EXC_LOG_ACAO==TRUE  & IS_PROGRAMAS_NOVOS==TRUE & IS_EXC_LOG_PROGRAMA==FALSE),]

write.csv2(acoes_planejamento, "data/acoes_incluidas_excluidas.csv", row.names=F)
