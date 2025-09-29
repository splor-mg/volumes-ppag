ler_indicadores_planejamento = function(caminho){
  source('config/helper_ler_bancos.R', encoding = 'UTF-8')
  caminho = ultimo_banco_modificado(caminho)
  cat("     Utilizando ", caminho, "... \n")
  
  if(grepl(".+txt$", caminho)){
    
    indicadores = load_indicadores(caminho)
    names(indicadores) = removeAcentos(make.names(names(indicadores)))
    
  } else if(grepl(".+xlsx$", caminho)){
    
    indicadores = data.table(read_excel(caminho, sheet=1))
    names(indicadores) = removeAcentos(names(indicadores))
    names(indicadores) = removeEspacos(names(indicadores))
    
    indicadores = indicadores[!is.na(codigo.do.programa)]
    setnames(indicadores, "em.apuracao?", "em.apuracao.")
    
    indicadores[, indice.de.referencia:=as.numeric(indice.de.referencia)]
    varsValores = names(indicadores)[grepl("previsao.+(\\d{4})", names(indicadores), ignore.case = T)]
    
    indicadores = indicadores[, (varsValores) := lapply(.SD, as.numeric), 
                              .SDcols = which(names(indicadores) %in% varsValores)]
    
    if("POSIXt" %in% indicadores[, class(data.de.apuracao)]){
      indicadores[, data.de.apuracao := format(data.de.apuracao, "%d/%m/%Y")]  
    }
    
  }
  
  varsValores = names(indicadores)[grepl("previsao.+(\\d{4})", names(indicadores), ignore.case = T)]
  
  novos_nomes = c("PROGRAMA_COD", 
                  "PROGRAMA_DESC", 
                  "EXC_LOGICA_PROG", 
                  "INDICADOR", 
                  "EXC_LOGICA_IND", 
                  "UNID_MEDIDA", 
                  "INDICE_REF", 
                  "IS_APURACAO",     
                  "DATA_APURACAO", 
                  paste0("VL_PREVISTO_", gsub(".+(\\d{4})", "\\1", varsValores, ignore.case = T))
    )
  
    # Lê o primeiro ano do arquivo anos.txt
    anos = ler_anos()
    primeiro_ano = min(anos)
    
    nomes_esperados = c("codigo.do.programa", 
                        "nome.do.programa", 
                        "exclusao.logica.do.programa", 
                        "indicador", 
                        "exclusao.logica.do.indicador", 
                        "unidade.de.medida", 
                        "indice.de.referencia", 
                        paste0("em.apuracao...", primeiro_ano, "."), 
                        "data.de.apuracao", 
                        varsValores)
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(indicadores))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_indicadores_planejamento: Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada no banco")
  }
  
  setnames(indicadores, nomes_esperados, novos_nomes)
  
  indicadores = trata_exc_logica(indicadores)
  
  indicadores = indicadores[substr(toupper(EXC_LOGICA_PROG),1,1)=="F" & substr(toupper(EXC_LOGICA_IND),1,1)=="F", ]
  
  indicadores = indicadores[, novos_nomes[!grepl("^EXC_LOGICA_.+", novos_nomes)], with=F]
  
  indicadores[, PROGRAMA_COD := as.numeric(PROGRAMA_COD)]
  
  verificaTipoVariaveis(
    indicadores, 
    c("PROGRAMA_DESC", "INDICADOR", "UNID_MEDIDA", 
      "IS_APURACAO", "DATA_APURACAO")
    )
  
  indicadores[, DATA_APURACAO := format(as.Date(DATA_APURACAO, "%d/%m/%Y"), "%d/%m/%Y")]
  
  # ====================================================================================
  # Testes de consistência do banco de indicadores
  # Teste 1: Existe data de apuração do indicador mas não há valor de referência
  INDICE_REF_NA = indicadores[!is.na(DATA_APURACAO) & is.na(INDICE_REF), 
                              list(PROGRAMA_COD, PROGRAMA_DESC, INDICADOR, DATA_APURACAO)]
  
  if(nrow(INDICE_REF_NA) > 0){
    
    warningIndicadores = function(programa_cod, base){
      
      return(c(base[PROGRAMA_COD==programa_cod, unique(paste("PROGRAMA:" , PROGRAMA_COD, PROGRAMA_DESC, sep=" "))],
               base[PROGRAMA_COD==programa_cod, unique(paste("IND:", INDICADOR, "DATA:", DATA_APURACAO))]))
      
    }
    
    msg = paste0("\nEm ler_indicadores_planejamento():\nTeste 1: Existe data de apuração do indicador mas ",
                 "não há valor do Índice de Referência\n")
    
    warning(paste(rep("=", nchar(msg)+2), collapse = ""), 
            msg,
            paste(unlist(lapply(INDICE_REF_NA[, unique(PROGRAMA_COD)], function(x){
              warningIndicadores(x, INDICE_REF_NA)})), collapse="\n"), 
            "\n",
            paste(rep("=", nchar(msg)+2), collapse = ""), 
            collapse="\n")
  }
  
  return(indicadores)
  
}
