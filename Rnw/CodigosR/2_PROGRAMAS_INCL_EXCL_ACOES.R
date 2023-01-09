  # INICIO TABELA 
  if(nrow(programas)>0){ 
  for(i in 1:nrow(programas)){ 
 
    programa = programas[i,] 
    COD_PROGRAMA = programa[, unique1(PROGRAMA_COD)] 
     
    cat("\\newgeometry{left=3pt,right=3pt, top=2cm}\n") 
    cat("\\setlength{\\tabcolsep}{2.5pt}\n") 
    cat("\\renewcommand*{\\arraystretch}{1.3}\n") 
    cat("\\fonteOito\n") 
    cat("\\pagestyle{programas_excluidos_incluidos}\n") 
     
    cat("\\vspace*{-0.07cm}\n") 
    source(paste0(dir_codigosR, "/PROGRAMAS_INCL_EXCL_LAYOUT.R"), encoding = "UTF-8") 
     
    cat("\\vspace*{-0.55cm}\n") 
     
    acao_programa = acoes[PROGRAMA_COD==COD_PROGRAMA, ] 
    lista_uos = sort(acao_programa[PROGRAMA_COD==COD_PROGRAMA, unique(UO_COD)]) 
     
    if(nrow(acao_programa) >0) cat(gera_box_titulo("AÇÕES", cor_de_fundo = "gray!80")) 
     
    for(uo in lista_uos){ 
       
      acao_programa_uo = acao_programa[UO_COD==uo, ] 
      lista_acoes = sort(acao_programa_uo[, unique(ACAO_COD)]) 
       
      cat(gera_box_titulo(acao_programa_uo[, paste0(formatC(unique1(UO_COD),width = 5, flag = "0")," - ", 
                                                    unique1(UO_DESC))], cor_de_fundo = "gray!70", width="17.95")) 
       
      cat("\\vspace*{-0.72cm}\n") 
       
      for(acao_codigo in lista_acoes){ 
        acao = acao_programa_uo[ACAO_COD==acao_codigo, ] 
        source(paste0(dir_codigosR, "/ACOES_INCL_EXCL_LAYOUT.R"), encoding = "UTF-8") 
      } 
      cat("\\vspace*{1.4cm}\n") 
    } 
  } 
  } 
  # FIM TABELA 
