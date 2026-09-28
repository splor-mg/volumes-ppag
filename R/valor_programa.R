# ========================================================================================
# Dependências: BASE_QDD_FISCAL.xlsx, BASE_QDD_INVESTIMENTO.xlsx
# Dependência dos anos seguintes ao exercício: programas_planejamento.txt
# 1. Testa os valores por programa desses qdd's em relação ao programa_planejamento.txt
# 2. Gera o banco volume3/data/valores_programa.csv para quadro do Volume 3
#    - exercício (QDD): todas as linhas de despesa
#    - anos seguintes: apenas a linha 5. TOTAL, com VL_PROG_TOTAL de programas_planejamento
#      (não há QDD plurianual); as demais linhas ficam sem valor ("-")
# ========================================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/ler_bancos_SISOR.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("testes/testes.R", encoding = "UTF-8")

qdd_fiscal = ler_BASE_QDD_FISCAL("bancos/BASE_QDD_FISCAL.xlsx")
qdd_fiscal[, BASE:="FISCAL"]

qdd_invest = ler_BASE_QDD_INVESTIMENTO("bancos/BASE_QDD_INVESTIMENTO.xlsx")
qdd_invest[, BASE:="INVESTIMENTO"]

qdd = rbind(qdd_fiscal, qdd_invest, fill=T)
rm(qdd_fiscal, qdd_invest)

# ============================================================
# Teste: Valores totais anuais devem ser iguais entre as
# bases programa_planejamento e BASE_QDD
test_qdd_programa_planejamento(qdd, "bancos/programas_planejamento")

# Atribui Despesa Corrente, Capital e Orçamento de Investimento (Total dos QDD Investimentos)
qdd[BASE=="FISCAL", DESPESA:= "2. Despesas Correntes"]
qdd[BASE=="FISCAL" & CATEGORIA_COD==4, DESPESA:= "3. Despesas de Capital"]
qdd[BASE=="FISCAL" & CATEGORIA_COD==9, DESPESA:= "1. ORÇAMENTO FISCAL"]
qdd[BASE=="INVESTIMENTO", DESPESA:= "4. ORÇAMENTO DE INVESTIMENTO"]

qdd = qdd[, c("PROGRAMA_COD", "DESPESA", names(qdd)[grepl("^VL.+", names(qdd))]), with=F]
qdd[is.na(qdd)] = 0

qdd = melt(qdd, id.vars = c("PROGRAMA_COD", "DESPESA"), variable.name = "ANO",
           value.name = "VL_QDD", variable.factor = F)

ANO_DESC_exemplo = qdd[1, unique(ANO)]

geraBancoPossibilidades = function(programa, ANO_DESC=ANO_DESC_exemplo){

  # =====================================================================================
  # Há programas que não possuem nenhuma despesa de capital, ou corrente, ou mesmo de
  # investimentos. Essa função gera um banco zerado para todas para determinado programa
  # com todas as possibilidades esperadas, a saber 2. Despesas Correntes,
  # 3. Despesas de Capital ou 4. ORÇAMENTO DE INVESTIMENTO
  # =====================================================================================

  return(data.table(PROGRAMA_COD=rep(programa, 3),
                    DESPESA = c("2. Despesas Correntes", "3. Despesas de Capital", "4. ORÇAMENTO DE INVESTIMENTO"),
                    ANO=rep(ANO_DESC, 3),
                    VL_QDD=rep(0,3)))
}

qdd = rbind(qdd, rbindlist(lapply(qdd[, unique(PROGRAMA_COD)], geraBancoPossibilidades)))

qdd = data.table(reshape2::dcast(qdd, "PROGRAMA_COD + DESPESA ~ ANO",
                                 fun.aggregate = sum,
                                 margins = c("PROGRAMA_COD", "DESPESA"),
                                 value.var = "VL_QDD"))

# Linha que apresenta o total de todos os programas
qdd = qdd[!as.character(PROGRAMA_COD)=="(all)", ]

qdd[, PROGRAMA_COD:=as.numeric(as.character(PROGRAMA_COD))]
qdd[, DESPESA:=as.character(DESPESA)]

qdd[DESPESA=="(all)", DESPESA:="5. TOTAL"]
qdd = qdd[order(PROGRAMA_COD, DESPESA)]

# ============================================================
# Anos seguintes ao exercício: sem QDD plurianual, só o total do
# programa (programas_planejamento) está disponível. As colunas
# mantêm o prefixo VL_QDD_ para que os .Rnw leiam os 4 anos.
# As linhas de despesa sem valor ficam NA (o Orçamento Fiscal,
# soma de NA, também fica NA).
programa_planejamento = ler_programa_planejamento("bancos/programas_planejamento")

anos_qdd = gsub("VL_QDD_", "", names(qdd)[grepl("^VL_QDD_", names(qdd))])
vars_prog_total = grep("^VL_PROG_TOTAL_", names(programa_planejamento), value = TRUE)
vars_prog_total = vars_prog_total[!gsub("VL_PROG_TOTAL_", "", vars_prog_total) %in% anos_qdd]

prog_total = programa_planejamento[, lapply(.SD, mean), by = "PROGRAMA_COD", .SDcols = vars_prog_total]
setnames(prog_total, vars_prog_total, gsub("VL_PROG_TOTAL_", "VL_QDD_", vars_prog_total))
prog_total[, DESPESA := "5. TOTAL"]

qdd = merge(qdd, prog_total, by = c("PROGRAMA_COD", "DESPESA"), all.x = TRUE)

indice_vars_vl = which(grepl("^VL.+", names(qdd)))

# Banco que apresenta o total do Orçamento Fiscal por Programa
qdd_orcamento_fiscal = qdd[PROGRAMA_COD!=999 & grepl("^(2|3).+", DESPESA),
                           lapply(.SD, sum),
                           by="PROGRAMA_COD",
                           .SDcols = indice_vars_vl][, DESPESA:= "1. ORÇAMENTO FISCAL"]

qdd = rbind(qdd, qdd_orcamento_fiscal)[order(PROGRAMA_COD, DESPESA)]

qdd[, DESPESA := correcaoCaracteresEspeciais(DESPESA, caracteres)]
qdd = qdd[, (names(qdd)[indice_vars_vl]):= lapply(.SD, formatarNum), .SDcols = indice_vars_vl]
qdd[is.na(qdd)] = "-"

write.csv2(qdd, "data/valores_programa.csv", row.names=F)
