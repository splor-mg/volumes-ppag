# ==========================================================
# Organiza sumário do volume 2, ordenando os quadros por
# Setor de Governo e UO
# ==========================================================

source("config/ler_bancos/ler_acoes_planejamento.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")

acoes_planejamento = ler_acoes_planejamento("bancos/acoes_planejamento")
acoes_planejamento[, OUTROS_PODERES:=is_outros_poderes(acoes_planejamento)]

sumario = acoes_planejamento[, list(OUTROS_PODERES, SETOR_DE_GOVERNO, UO_COD, UO_DESC)]
sumario = sumario[!duplicated(sumario)]
sumario = sumario[order(OUTROS_PODERES, SETOR_DE_GOVERNO, UO_COD, na.last = T)]

write.csv2(sumario, "data/sumario_v2.csv", row.names = F)
