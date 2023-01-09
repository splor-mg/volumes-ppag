load_sigplan = function(base) {
  txt = readLines(base)
  txt[1] = gsub(pattern = '\\|$|\\|\\|$', replacement = '', x = txt[1])
  txt[-1] = gsub(pattern = '\\|$', replacement = '', x = txt[-1])
  
  x = readr::read_delim(
    file = txt,
    delim = '|', 
    locale = readr::locale('pt', encoding = 'Latin1'),
    quote = '',
    na = ''
  )
  
  return(x)
}

# Programas
programas = load_sigplan('data_raw/sigplan/programas_planejamento.txt')
readr::problems(programas)
dplyr::glimpse(programas)
save(programas, file = 'data_raw/sigplan/programas_planejamento.Rdata')

programas2020 = load_sigplan('data_raw/sigplan/programas_planejamento_2020.txt')
readr::problems(programas2020)
dplyr::glimpse(programas2020)

acoes = load_sigplan('data_raw/sigplan/acoes_planejamento.txt')
readr::problems(acoes)
dplyr::glimpse(acoes)
save(acoes, file = 'data_raw/sigplan/acoes_planejamento.Rdata')

localizadores = load_sigplan('data_raw/sigplan/localizadores_Todos_planejamento.txt')
readr::problems(localizadores)
dplyr::glimpse(localizadores)
save(localizadores, file = 'data_raw/sigplan/localizadores_Todos_planejamento.Rdata')

indicadores = load_sigplan('data_raw/sigplan/indicadores_planejamento.txt')
readr::problems(indicadores)
dplyr::glimpse(indicadores)
save(indicadores, file = 'data_raw/sigplan/indicadores_planejamento.Rdata')

