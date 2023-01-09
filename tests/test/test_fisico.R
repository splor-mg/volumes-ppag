# Os valores financeiros totais da base ação (para cada ano do plano ou revisão) 
# e os valores totais da base localizadores devem ser iguais.
library(dplyr)
library(tidyr)


# Total Ação x Localizadores ----------------------------------------------
x = base$acao %>% 
  filter(`Exclusão Lógica do Programa` == 'Não',
         `Exclusão Lógica da Ação`     == 'Não') %>% 
  summarise_at(vars(contains('Física')), sum, na.rm=TRUE) %>% 
  unlist()

y = base$localizadores %>% 
  filter(`Exclusão Lógica do Programa`    == 'FALSE',
         `Exclusão Lógica da Ação`        == 'FALSE',
         `Exclusão Lógica do Localizador` == 'Não') %>% 
  summarise_at(vars(contains('Física')), sum, na.rm = TRUE) %>% 
  unlist()

label_x = paste(names(x), '- Base Ação')
label_y = paste(names(y), '- Base Localizadores')

test_equal(x, y,
           label_x = label_x,
           label_y = label_y,
           descricao = paste(names(x), '(base Ação) =', 
                             names(y), paste('(base Localizadores)')),
           contexto = "Total Físico")

# Por Ação
x = base$acao %>% 
  filter(`Exclusão Lógica do Programa` == 'Não',
         `Exclusão Lógica da Ação`     == 'Não') %>% 
  group_by(`Código da Ação`) %>% 
  summarise_at(vars(contains('Física')), sum, na.rm=TRUE) %>% 
  gather(key='Ano',value='Valor Base Ação', -`Código da Ação`) %>% 
  mutate(Ano = readr::parse_number(Ano))

y = base$localizadores %>% 
  filter(`Exclusão Lógica do Programa`    == 'FALSE',
         `Exclusão Lógica da Ação`        == 'FALSE',
         `Exclusão Lógica do Localizador` == 'Não') %>% 
  group_by(`Código da Ação`) %>% 
  summarise_at(vars(contains('Física')), sum, na.rm=TRUE) %>% 
  gather(key='Ano',value='Valor Base Localizadores', -`Código da Ação`) %>% 
  mutate(Ano = readr::parse_number(Ano))

tbl = x %>% 
  full_join(y) %>% 
  replace(., is.na(.), 0)

tbl = tbl %>% 
  mutate(Diff = `Valor Base Ação` - `Valor Base Localizadores`)

fail = tbl %>% filter(Diff != 0)

label_x = paste('Físico Base Ação')
label_y = paste('Físico Base Localizadores')

if(nrow(fail) > 0) {
  test_equal(fail$`Valor Base Ação`, fail$`Valor Base Localizadores`,
             label_x = label_x,
             label_y = label_y,
             descricao = paste(fail$Ano, '- Ação', fail$`Código da Ação`),
             contexto = "Físico Ação")
} else {
  test_equal(1, 1,
             label_x = label_x,
             label_y = label_y,
             descricao = 'Físico por Ação',
             contexto = "Físico Ação")
}
