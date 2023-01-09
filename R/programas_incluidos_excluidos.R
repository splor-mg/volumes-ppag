# ===========================================================================
# 1. Corrige caracteres especiais das variáveis texto
# 2. Insere variáveis Multissetorial com base no banco de acoes_planejamento
# ===========================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
options(scipen = 999)

programas = ler_programa_incluido_excluido("bancos/programas_planejamento")

vars = c("PROGRAMA_DESC", "IS_EXC_LOGICA", "IS_PROGRAMA_NOVO", "JUSTIF_INC_EXC", "OBJETIVO",
         "ORGAO_COD", "ORGAO_DESC")

vars = names(programas)[names(programas) %in% vars]
ind_varsTexto = which(names(programas) %in% vars)

programas  = programas[, (vars):= lapply(.SD, function(x){ correcaoCaracteresEspeciais(x, caracteres)}),
                       .SDcols = ind_varsTexto]

# ====================================================
# Insere Programa Unissetorial ou Multissetorial

acoes_planejamento = ler_acoes_incluidas_excluidas("bancos/acoes_planejamento")
acoes_planejamento = acoes_planejamento[, list(UO_ACAO = paste(unique(UO_COD), collapse = "_"),
                                               Freq = length(unique(UO_COD))), by=list(PROGRAMA_COD)]
acoes_planejamento[, SETOR:= "UNISSETORIAL"]
acoes_planejamento[Freq>1, SETOR:= "MULTISSETORIAL"]
acoes_planejamento[Freq>1, UO_ACAO:=NA]

programas = mergeDT(programas, acoes_planejamento, by="PROGRAMA_COD", all=T)

if("Apenas no Banco X" %in% programas[, unique(merge)]){
  warning(paste0("programas_incluidos_excluidos.R: Há programas que não possuem ações, assim não tem classificação ",
                 " entre unissetorial/multissetorial. É o caso do programa ",
                 programas[merge=="Apenas no Banco X", paste(unique(PROGRAMA_COD), collapse=", ")], "\n",
                 "Esses programas não devem ser considerados Em Volume 2 ANEXO IV. Verificar se estes aparecem!\n"))
}
programas[Freq==1 & UO_COD!=as.numeric(UO_ACAO), SETOR:="MULTISSETORIAL"]
programas[is.na(SETOR), SETOR:=""]

programas[, c("Freq", "UO_ACAO"):=NULL]


# if(length(programas[, unique(merge)])>1){
#   warning("Em mergeDT(programas_incluidos_excluidos, acoes_incluidos_excluidos... para obter SETOR, a variável merge ",
#           " apresenta ", paste(programas[, unique(merge)], collapse = " "))
# }

programas[, merge:=NULL]

programas = programas[!(IS_EXC_LOGICA==TRUE & IS_PROGRAMA_NOVO==TRUE), ]

write.csv2(programas, "data/programas_incluidos_excluidos.csv", row.names=F)
