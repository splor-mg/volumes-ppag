# ====================================================
# Funções para abrir bancos provenientes do SISOR:
#
# 1. bancos/BASE_QDD_FISCAL.xlsx
# 2. bancos/BASE_QDD_INVESTIMENTO.xlsx
# 3. bancos/BASE_QDD_PLURIANUAL.xlsx
# 4. bancos/BASE_QDD_PLURIANUAL_INVEST.xlsx
# ====================================================


source("config/helper_ler_bancos.R", encoding = "UTF-8")

ler_BASE_QDD_FISCAL = function(caminho){
  
  #==============================================================================
  # Função para abir o banco BASE_QDD_FISCAL.xlsx
  # Baseada na função trataQDD_Fiscal desenvolvida no projeto LOA
  #==============================================================================
  
  qdd = data.table(readxl::read_excel(caminho, sheet=1))
  
  names(qdd) = toupper(removeAcentos(names(qdd)))
  
  nomes_esperados = c("ANO", "COD_UO", "UO", "CATEGORIA", "GRUPO_DESPESA", "MODALIDADE", 
                      "ELEMENTO_DESPESA","FONTE", "IPU", "FUNCAO", "PROGRAMA", "ACAO",
                      "VALOR FINAL (R$)", 
                      "IAG", "NOME_ACAO", "NOME_PROGRAMA")
  
  novos_nomes =  c("ANO", "UO_COD", "UO_DESC", "CATEGORIA_COD", "GRUPO_COD", "MODALIDADE_COD", 
                   "ELEMENTO_COD","FONTE_COD", "IPU_COD", "FUNCAO_COD", "PROGRAMA_COD", "ACAO_COD",
                   paste0("VL_QDD_", qdd[, mean(ANO)]), 
                   "IAG_COD", "ACAO_DESC", "PROGRAMA_DESC")
  
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(qdd))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_BASE_QDD_FISCAL(): Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }
  
  setnames(qdd, nomes_esperados, novos_nomes)
  
  qdd = qdd[, novos_nomes, with=F]

  verificaTipoVariaveis(qdd, c("UO_DESC", "ACAO_DESC", "PROGRAMA_DESC"))
  
  if(TRUE %in% qdd$VL_LOA<0){
     warning("BASE_QDD_FISCAL: Há valores negativos na(s) linha(s) ", 
             paste0(which(qdd$VL_LOA<0)+1, collapse=", "))
  }
  
  if(TRUE %in% (qdd$VL_LOA==0)){
      warning("BASE_QDD_FISCAL: Há valores iguais a zero na(s) linha(s) ", 
              paste0(which(qdd$VL_LOA==0)+1, collapse=", "))
  }
     
  return(qdd)
}


ler_BASE_QDD_INVESTIMENTO = function(caminho){
  
  #==============================================================================
  # Função para abir o banco BASE_QDD_INVESTIMENTO.xlsx
  # Baseada na função trataQDD_Investimento desenvolvida no projeto LOA
  #==============================================================================
  
  qdd_investimento = data.table(readxl::read_excel(caminho, sheet=1))
  names(qdd_investimento) = toupper(removeAcentos(names(qdd_investimento)))
  
  nomes_esperados = c("ANO", "COD_UO", "UO", "FUNCAO", "PROGRAMA", "ACAO", 
                      "VALOR (R$)", 
                      "IAG", "CATEGORIA", "COD_FONTE", "NOME_ACAO", "NOME_PROGRAMA")
  
  novos_nomes =  c("ANO", "UO_COD", "UO_DESC", "FUNCAO_COD", "PROGRAMA_COD", "ACAO_COD", 
                   paste0("VL_QDD_", qdd_investimento[, mean(ANO)]), 
                   "IAG_COD", "CATEGORIA_INVEST", "FONTE_COD", "ACAO_DESC","PROGRAMA_DESC")
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(qdd_investimento))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_BASE_QDD_INVESTIMENTO(): Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }
  
  setnames(qdd_investimento, nomes_esperados, novos_nomes)
  
  qdd_investimento = qdd_investimento[, novos_nomes, with=F]
  
  verificaTipoVariaveis(qdd_investimento, c("UO_DESC", "ACAO_DESC", "PROGRAMA_DESC", "CATEGORIA_INVEST"))
  
  if(TRUE %in% qdd_investimento$VL_LOA<0){
    warning("BASE_QDD_INVESTIMENTO: Há valores negativos na(s) linha(s) ", 
            paste0(which(qdd_investimento$VL_LOA<0)+1, collapse=", "))
  }
  
  if(TRUE %in% (qdd_investimento$VL_LOA==0)){
    warning("BASE_QDD_INVESTIMENTO: Há valores iguais a zero na(s) linha(s) ", 
            paste0(which(qdd_investimento$VL_LOA==0)+1, collapse=", "))
  }
  
  return(qdd_investimento)
}


ler_BASE_QDD_PLURIANUAL = function(caminho){
  
  #==============================================================================
  # Função para abir o banco BASE_QDD_PLURIANUAL.xlsx
  #==============================================================================
  
  qdd = data.table(readxl::read_excel(caminho, sheet=1))
  setnames(qdd, "ACAO", "ACAO_DESC")
  
  names(qdd) = toupper(removeAcentos(names(qdd)))
  
  vars_VL = names(qdd)[grepl("^VALOR.+\\d{4}", names(qdd))]
  anos = as.numeric(gsub("VALOR.+(\\d{4})", "\\1", vars_VL))
  
  nomes_esperados = c("ANO", "COD_UO", "DESC_UO", "FUNCAO", "COD_PROGRAMA", "ACAO", "CATEGORIA", 
                      "GRUPO_DESPESA", "FONTE", "IPU", "IAG", "PROGRAMA", vars_VL)
  
  novos_nomes =  c("ANO", "UO_COD", "UO_DESC", "FUNCAO_COD", "PROGRAMA_COD", "ACAO_COD","CATEGORIA_COD", 
                   "GRUPO_COD", "FONTE_COD","IPU_COD", "IAG_COD", "PROGRAMA_DESC", paste0("VL_QDD_", anos))
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(qdd))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_BASE_QDD_PLURIANUAL(): Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), " não encontrada(s) no banco")
  }
  
  setnames(qdd, nomes_esperados, novos_nomes)
  
  qdd = qdd[, c(novos_nomes[!grepl(paste0("VL_QDD_", min(anos)), novos_nomes)], "ACAO_DESC"), with=F]
  
  verificaTipoVariaveis(qdd, c("UO_DESC", "ACAO_DESC", "PROGRAMA_DESC"))
  
  verificaVars_VL = function(x, qdd){
    if(T %in% (qdd[, get(x)]<0)){
      return(paste("BASE_QDD_PLURIANUAL ", x,": Há valores negativos na(s) linha(s) ", 
                   paste0(which(qdd[, get(x)]<0)+1, collapse=", ")))
    } else{
      return(NA)
    }
  }
  
  avisos = lapply(names(qdd)[grepl("^VL.+", names(qdd))], function(x) verificaVars_VL(x, qdd))
  
  if(length(avisos[!is.na(avisos)])>0){
    warning(paste0(avisos[!is.na(avisos)], collapse="\n"))
    }
  
  return(qdd)
}


ler_BASE_QDD_PLURIANUAL_INVEST = function(caminho){
  
  #==============================================================================
  # Função para abir o banco BASE_QDD_PLURIANUAL_INVEST.xlsx
  #==============================================================================
  
  qdd_invest = data.table(readxl::read_excel(caminho, sheet=1))
  setnames(qdd_invest, "ACAO", "ACAO_DESC")
  
  names(qdd_invest) = toupper(removeAcentos(names(qdd_invest)))
  
  vars_VL = names(qdd_invest)[grepl("^VALOR.+\\d{4}", names(qdd_invest))]
  anos = as.numeric(gsub("VALOR.+(\\d{4})", "\\1", vars_VL))
  
  nomes_esperados = c("ANO", "COD_UO", "DESC_UO", "FUNCAO", "COD_PROGRAMA", "ACAO", "CATEGORIA", 
                      "FONTE", "IAG", "PROGRAMA", vars_VL)
  
  novos_nomes =  c("ANO", "UO_COD", "UO_DESC", "FUNCAO_COD", "PROGRAMA_COD", "ACAO_COD","CATEGORIA_INVEST", 
                   "FONTE_COD", "IAG_COD", "PROGRAMA_DESC", paste0("VL_QDD_", anos))
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(qdd_invest))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_BASE_QDD_PLURIANUAL_INVEST(): Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), " não encontrada(s) no banco")
  }
  
  setnames(qdd_invest, nomes_esperados, novos_nomes)
  
  qdd_invest = qdd_invest[, c(novos_nomes[!grepl(paste0("VL_QDD_", min(anos)), novos_nomes)], "ACAO_DESC"), with=F]
  
  verificaTipoVariaveis(qdd_invest, c("UO_DESC", "ACAO_DESC", "PROGRAMA_DESC"))
  
  verificaVars_VL = function(x, qdd_invest){
    if(T %in% (qdd_invest[, get(x)]<0)){
      return(paste("BASE_QDD_PLURIANUAL_INVEST ", x,": Há valores negativos na(s) linha(s) ", 
                   paste0(which(qdd_invest[, get(x)]<0)+1, collapse=", ")))
    } else{
      return(NA)
    }
  }
  
  avisos = lapply(names(qdd_invest)[grepl("^VL.+", names(qdd_invest))], function(x) verificaVars_VL(x, qdd_invest))
  
  if(length(avisos[!is.na(avisos)])>0){
    warning(paste0(avisos[!is.na(avisos)], collapse="\n"))
  }
  
  return(qdd_invest)
}
