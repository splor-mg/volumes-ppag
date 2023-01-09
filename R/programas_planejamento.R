# ===========================================================================
# 1. Corrige caracteres especiais das variáveis texto
# 2. Insere variáveis Multissetorial com base no banco de acoes_planejamento
# ===========================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/helper_ler_bancos.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
options(scipen = 999)

programa_planejamento = ler_programa_planejamento("bancos/programas_planejamento")

vars = c("PROGRAMA_DESC", "AREA_TEMATICA_DESC", 
  "OBJETIVOS_ESTRATEGICOS", "DIRETRIZES_ESTRATEGICAS", "UO_DESC", "OBJETIVO",
         "JUSTIFICATIVA", "OBJ_DESENV_SUSTENTAVEL", "OBJ_DESENV_SUSTENTAVEL_DESC")

vars = names(programa_planejamento)[names(programa_planejamento) %in% vars]

ind_varsTexto = which(names(programa_planejamento) %in% vars)

programa_planejamento  = programa_planejamento[,
                                               (vars):= lapply(.SD,
                                                               function(x){ correcaoCaracteresEspeciais(x, caracteres)
                                                                 }), .SDcols = ind_varsTexto]


vars_VL = names(programa_planejamento)[grepl("^VL", names(programa_planejamento))]
ind_vars_VL = which(names(programa_planejamento) %in% vars_VL)

programa_planejamento  = programa_planejamento[, (vars_VL):= lapply(.SD, formatarNum), .SDcols = ind_vars_VL]
programa_planejamento[is.na(programa_planejamento)] = "-"

# ====================================================
# Insere Programa Unissetorial ou Multissetorial

acoes_planejamento = ler_acoes_planejamento("bancos/acoes_planejamento")
acoes_planejamento = acoes_planejamento[, list(UO_ACAO = paste(unique(UO_COD), collapse = "_"),
                                               Freq = length(unique(UO_COD))), by=list(PROGRAMA_COD)]
acoes_planejamento[, SETOR:= "UNISSETORIAL"]
acoes_planejamento[Freq>1, SETOR:= "MULTISSETORIAL"]
acoes_planejamento[Freq>1, UO_ACAO:=NA]

programa_planejamento = mergeDT(programa_planejamento, acoes_planejamento, by="PROGRAMA_COD", all=T)

if("Apenas no Banco X" %in% programa_planejamento[, unique(merge)]){
  warning(paste0("programa_planejamento.R: Há programas que não possuem ações, assim não tem classificação ",
                 " entre unissetorial/multissetorial. É o caso de ", 
                 programa_planejamento[merge=="Apenas no Banco X", paste(unique(PROGRAMA_COD), collapse=", ")], "\n"))
}

programa_planejamento[Freq==1 & UO_COD!=as.numeric(UO_ACAO), SETOR:="MULTISSETORIAL"]
programa_planejamento[is.na(SETOR), SETOR:=""]

programa_planejamento[, c("Freq", "UO_ACAO"):=NULL]

if(length(programa_planejamento[, unique(merge)])>1){
  warning("Em mergeDT(programa_planejamento, acoes_planejamento... para obter SETOR, a variável merge ",
          " apresenta ", paste(programa_planejamento[, unique(merge)], collapse = " "))
}

write.csv2(programa_planejamento, "data/programa_planejamento.csv", row.names=F)
