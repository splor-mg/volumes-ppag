library(reest)
library(readxl)
source('config/helper_ler_bancos.R', encoding = 'utf-8')

config = yaml::yaml.load_file("config/config.yaml")

# Cria ambiente "protegido" de dados
base <- new.env()

# Prepara bases que devem ser testados de acordo com arquivo config
run_dados_ppag <- function() {
  assign("acao", load_acoes("bancos/acoes_planejamento_2020.txt"), envir = base)
  assign("programa", load_programas("bancos/programas_planejamento_2020.txt"), envir = base)
  assign("localizadores", load_localizadores("bancos/localizadores_Todos_planejamento_2020.txt"), envir = base)
  assign("qdd_fiscal", ler_loa_desp("bancos/BASE_QDD_FISCAL.xlsx"), envir = base)
  assign("qdd_invest", read_excel("bancos/BASE_QDD_INVESTIMENTO.xlsx"), envir = base)
  assign("qdd_plurianual", ler_loa_desp("bancos/BASE_QDD_PLURIANUAL.xlsx"), envir = base)
  assign("qdd_plurianual_invest", read_excel("bancos/BASE_QDD_PLURIANUAL_INVEST.xlsx"), envir = base)
}

run_dados_ppag()

lockEnvironment(base, bindings = TRUE)
