library(dplyr)

base$acao %>% 
  filter(`Exclusão Lógica da Ação` == 'Não') %>% 
  summarise(nd = n_distinct(`Código da Ação`))

base$localizadores %>% 
  filter(`Exclusão Lógica da Ação` == FALSE) %>% 
  summarise(nd = n_distinct(`Código da Ação`))
  
