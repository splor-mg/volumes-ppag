  # INICIO TABELA 
   
  suppressWarnings(suppressMessages(require(data.table))) 
  dir_ppag = gsub("(.+PPAG).*", "\\1", getwd()) 
  dir_codigosR = paste0(dir_ppag, "/Rnw/CodigosR") 
  source(paste0(dir_ppag, "/config/funcoes.R"), encoding = "UTF-8") 
  source(paste0(dir_codigosR, "/2_PROGRAMAS_ACOES_SETOR_GOV.R"), encoding = "UTF-8") 
   
 
 
 
  programas_todos = ler_csv(paste0(dir_ppag, "/data/programas_incluidos_excluidos.csv")) 
   
  programas_incluidos = programas_todos[toupper(IS_PROGRAMA_NOVO)=="TRUE", ][order(PROGRAMA_COD)] 
  programas_excluidos = programas_todos[toupper(IS_EXC_LOGICA)=="TRUE", ][order(PROGRAMA_COD)] 
   
  acoes = ler_csv(paste0(dir_ppag, "/data/acoes_incluidas_excluidas.csv")) 
   
  anos = as.numeric(strsplit(readLines(paste0(dir_ppag, "/config/suporte/anos.txt")), " ")[[1]]) 
  ano_exercicio = min(anos) 
  ano_periodo = readLines("config/suporte/ppag.txt") 
  has_just_incl_excl = TRUE 
   
  cat(gera_cabecalho_progrmas_excl_incl("programas_excluidos_incluidos",  
                                        "PROGRAMAS INCLUÍDOS", ano_periodo, ano_exercicio)) 
   
  cat(contra_capa_titulo("ANEXO III - DEMONSTRATIVO DE PROGRAMAS E AÇÕES INCLUÍDOS E EXCLUÍDOS", tipo="section")) 
   
  cat(contra_capa_titulo("PROGRAMAS INCLUÍDOS", tipo="subsection")) 
  programas = programas_incluidos 
  source(paste0(dir_codigosR, "/2_PROGRAMAS_INCL_EXCL_ACOES.R"), encoding = "UTF-8") 
   
  cat(gera_cabecalho_progrmas_excl_incl("programas_excluidos_incluidos",  
                                        "PROGRAMAS EXCLUÍDOS", ano_periodo, ano_exercicio)) 
   
  cat(contra_capa_titulo("PROGRAMAS EXCLUÍDOS", tipo="subsection")) 
  programas = programas_excluidos 
  source(paste0(dir_codigosR, "/2_PROGRAMAS_INCL_EXCL_ACOES.R"), encoding = "UTF-8") 
   
 
 
 
   
  # Ações novas em programas existentes 
  acoes_incluidas = acoes[substr(toupper(IS_EXC_LOG_PROGRAMA),1,1)=="F" & toupper(IS_NOVA_ACAO)=="TRUE" & 
                          IS_PROGRAMAS_NOVOS==FALSE & IS_EXC_LOG_ACAO==FALSE, ] 
   
  acoes_incluidas$TIPO_ACAO = "INCLUÍDAS" 
   
  # Ações excluídas em programas existentes 
  acoes_excluidas = acoes[substr(toupper(IS_EXC_LOG_PROGRAMA),1,1)=="F" & toupper(IS_EXC_LOG_ACAO)=="TRUE" & 
                          IS_NOVA_ACAO==FALSE & IS_PROGRAMAS_NOVOS==FALSE, ] 
  acoes_excluidas$TIPO_ACAO = "EXCLUÍDAS" 
   
  acoes_inc_exc = rbind(acoes_excluidas, acoes_incluidas) 
  acoes_inc_exc = acoes_inc_exc[order(TIPO_ACAO, PROGRAMA_COD, UO_COD, ACAO_COD)] 
   
  cat(gera_cabecalho_progrmas_excl_incl("acoes_incl_exc", "AÇÕES INCLUÍDAS OU EXCLUÍDAS DE PROGRAMAS EXISTENTES",  
                                    ano_periodo, ano_exercicio)) 
   
  has_just_incl_excl = FALSE 
   
  cat(contra_capa_titulo("AÇÕES INCLUÍDAS OU EXCLUÍDAS DE PROGRAMAS EXISTENTES", tipo="subsection")) 
   
  source(paste0(dir_codigosR, "/2_ACOES_INCL_EXCL_COMPLETO.R"), encoding = "UTF-8") 
   
 
 
 
 
 
 
 
