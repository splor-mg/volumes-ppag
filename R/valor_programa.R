# ========================================================================================
# Dependências: BASE_QDD_FISCAL.xlsx, BASE_QDD_PLURIANUAL.xlsx, x
#                BASE_QDD_INVESTIMENTO.xlsx, BASE_QDD_PLURIANUAL_INVEST.xlsx
# 1. Testa os valores por programa desses qdd's em relação ao programa_planejamento.txt
# 2. Gera o banco volume3/data/valores_programa.csv para quadro do Volume 3
# ========================================================================================

source("config/ler_bancos_SIGPLAN.R", encoding = "UTF-8")
source("config/ler_bancos_SISOR.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("testes/testes.R", encoding = "UTF-8")

qdd_fiscal = rbind(ler_BASE_QDD_FISCAL("bancos/BASE_QDD_FISCAL.xlsx"),
                   ler_BASE_QDD_PLURIANUAL("bancos/BASE_QDD_PLURIANUAL.xlsx"),
                   fill=T)

qdd_fiscal[, BASE:="FISCAL"]

qdd_invest = rbind(ler_BASE_QDD_INVESTIMENTO("bancos/BASE_QDD_INVESTIMENTO.xlsx"),
                   ler_BASE_QDD_PLURIANUAL_INVEST("bancos/BASE_QDD_PLURIANUAL_INVEST.xlsx"),
                   fill=T)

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

indice_vars_vl = which(grepl("^VL.+", names(qdd)))

# Banco que apresenta o total do Orçamento Fiscal por Programa
qdd_orcamento_fiscal = qdd[PROGRAMA_COD!=999 & grepl("^(2|3).+", DESPESA), 
                           lapply(.SD, sum), 
                           by="PROGRAMA_COD", 
                           .SDcols = indice_vars_vl][, DESPESA:= "1. ORÇAMENTO FISCAL"]

qdd = rbind(qdd, qdd_orcamento_fiscal)[order(PROGRAMA_COD, DESPESA)]

qdd[, DESPESA := correcaoCaracteresEspeciais(DESPESA, caracteres)]
qdd  = qdd[, (names(qdd)[indice_vars_vl]):= lapply(.SD, formatarNum), .SDcols = indice_vars_vl]

write.csv2(qdd, "data/valores_programa.csv", row.names=F)
