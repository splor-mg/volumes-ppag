library(readr)

acoes_planejamento = read_delim(
  file = 'bancos/backup/acoes_planejamento_backup.txt', 
  delim = "|", quote = "", 
  locale = locale(encoding = 'Latin1', decimal_mark = ',')
  )

pb = problems(acoes_planejamento)
table(pb$expected)
table(pb$actual)
glimpse(acoes_planejamento)

acoes_planejamento[, "Código do Tema"] = 0
acoes_planejamento[, "Tema"] = 'Tema'

write.table(
  x = acoes_planejamento, 
  file = 'bancos/acoes_planejamento_mod.txt',
  sep = '|', 
  na = "", 
  quote = FALSE,
  row.names = FALSE
  )


