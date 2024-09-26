# ==========================================================
# Organiza sumário do volume 2, ordenando os quadros por
# Setor de Governo e UO
# ==========================================================
library(relatorios)

source("config/ler_bancos/ler_acoes_planejamento.R", encoding = "UTF-8")
source("config/formataTexto.R", encoding = "UTF-8")
source("config/funcoes.R", encoding = "UTF-8")

acoes_planejamento = ler_acoes_planejamento("bancos/acoes_planejamento")

# Função relatorios::is_outros_poderes precisa de coluna ano na base verificada
ano = as.numeric(unlist(strsplit(readLines("config/suporte/anos.txt", n = 1), "\\s+"))[1])

acoes_planejamento[, ANO:= ano ]
outros_poderes = ifelse(relatorios::is_outros_poderes(acoes_planejamento), 1, 2)

acoes_planejamento[, OUTROS_PODERES:=outros_poderes]
acoes_planejamento[, ANO := NULL]

sumario = acoes_planejamento[, list(OUTROS_PODERES, SETOR_DE_GOVERNO, UO_COD, UO_DESC)]
sumario = sumario[!duplicated(sumario)]
sumario = sumario[order(OUTROS_PODERES, SETOR_DE_GOVERNO, UO_COD, na.last = T)]

write.csv2(sumario, "data/sumario_v2.csv", row.names = F)