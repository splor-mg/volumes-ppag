library(tidyverse)
library(execucao)
library(relatorios)
library(data.table)
library(conflicted)
library(reest)

conflict_prefer("select", "dplyr")
conflict_prefer("filter", "dplyr")

options(pillar.sigfig = 20)

library(DataExplorer)

source('config/helper_ler_bancos.R', encoding = 'utf-8')

# PROGRAMAS
programas = load_programas('bancos/programas_planejamento_2020.txt') %>% as_tibble()

programas %>% 
  profile_missing() %>% 
  arrange(desc(pct_missing)) %>% 
  filter(num_missing>0)

programas %>% 
  filter(is.na(`Área Temática`)) %>% 
  select(`Código do Programa`, `Nome do Programa`) %>% 
  unique() %>% 
  copia()

programas %>% 
  filter(`Código do Programa` == '0005')

# ACOES
acoes = load_acoes('bancos/acoes_planejamento_2020.txt') %>% as_tibble()

# Projetos e Temas Estrategicos se aplicam apenas ao IAG 1.
acoes %>% 
  filter(`Código do Identificador de Ação Governamental (IAG)` == 1) %>% 
  profile_missing() %>% 
  filter(num_missing>0) %>% 
  arrange(desc(num_missing))

acoes %>% 
  filter(`Código do Identificador de Ação Governamental (IAG)` == 0) %>% 
  select(-contains('Estrat')) %>% 
  profile_missing() %>% 
  filter(num_missing>0) %>% 
  arrange(desc(num_missing))


# LOCALIZADORES
localizadores = load_localizadores('bancos/localizadores_todos_planejamento_2020.txt') %>% as_tibble()

# Projetos e Temas Estrategicos se aplicam apenas ao IAG 1.
localizadores %>% 
  filter(`Código do Identificador de Ação Governamental (IAG)` == 1) %>% 
  profile_missing() %>% 
  filter(num_missing>0) %>% 
  arrange(desc(num_missing))

localizadores %>% 
  filter(`Código do Identificador de Ação Governamental (IAG)` == 0) %>% 
  select(-contains('Estrat')) %>% 
  profile_missing() %>% 
  filter(num_missing>0) %>% 
  arrange(desc(num_missing))

localizadores %>% 
  filter(is.na(`Código da Área Temática`)) %>% 
  write_excel_csv2('~/localiz_missing_area_tematica.csv')

# INDICADORES
indicadores = 
  load_indicadores('bancos/indicadores_planejamento_2020.txt') %>% 
  as_tibble()

# Projetos e Temas Estrategicos se aplicam apenas ao IAG 1.
indicadores %>% 
  profile_missing() %>% 
  arrange(desc(pct_missing)) %>% 
  filter(num_missing>0)

indicadores %>% 
  filter(`Código do Identificador de Ação Governamental (IAG)` == 0) %>% 
  select(-contains('Estrat')) %>% 
  profile_missing() %>% 
  filter(num_missing>0) %>% 
  arrange(desc(num_missing))
