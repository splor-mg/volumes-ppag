  # INICIO TABELA 
   
  lista_programas = sort(acoes_inc_exc[, unique(PROGRAMA_COD)]) 
   
  for(COD_PROGRAMA in lista_programas){ # Primeira ordenação: por código do programa  
     
    programa = programas_todos[PROGRAMA_COD==COD_PROGRAMA,] 
     
    cat("\\newgeometry{left=3pt,right=3pt, top=2cm}\n") 
    cat("\\setlength{\\tabcolsep}{2.5pt}\n") 
    cat("\\renewcommand*{\\arraystretch}{1.3}\n") 
    cat("\\fonteOito\n") 
    cat("\\pagestyle{acoes_incl_exc}\n") 
     
    # Apresenta o layout do programa existente 
    source(paste0(dir_codigosR, "/PROGRAMAS_INCL_EXCL_LAYOUT.R"), encoding = "UTF-8") 
     
     
    lista_uos = sort(acoes_inc_exc[PROGRAMA_COD==COD_PROGRAMA, unique(UO_COD)]) 
     
    for(COD_UO in lista_uos){ 
       
      tipo_considerados = c() 
      end_figura = c() 
       
      cat("\\vspace*{-0.95cm}\n") # Controla o padding do box com o nome da UO 
       
      cat("\\begin{figure}[H]\n") 
      cat("\\fonteOito\n") 
       
      cat(gera_box_titulo(acoes_inc_exc[UO_COD==COD_UO,  
                                        paste0(formatC(unique1(UO_COD),width = 5, flag = "0"), " - ",  
                                                               unique1(UO_DESC))], cor_de_fundo = "gray!70")) 
     
      cat("\\vspace*{-0.7cm}\n") 
       
      acoes1 = acoes_inc_exc[UO_COD==COD_UO & PROGRAMA_COD==COD_PROGRAMA, ] 
       
      if(nrow(acoes1)>0){ 
      for(i in 1:nrow(acoes1)){ 
         
        if(!acoes1[i, TIPO_ACAO] %in% tipo_considerados){ 
          if(length(tipo_considerados)==1) cat("\\vspace*{1cm}\n") 
           
          cat(gera_box_titulo(paste("AÇÕES", acoes1[i, TIPO_ACAO]), cor_de_fundo = "gray!80")) 
          tipo_considerados = c(tipo_considerados, acoes1[i, TIPO_ACAO]) 
          if(length(tipo_considerados)==2) cat("\\vspace*{-0.75cm}\n") 
        } 
         
        acao = acoes1[i, ] 
        source(paste0(dir_codigosR, "/ACOES_INCL_EXCL_LAYOUT.R"), encoding = "UTF-8") 
         
        if(length(end_figura)==0){ 
          cat("\\end{figure}\n") 
          end_figura = c(end_figura, "x") 
          cat("\\vspace*{-0.5cm}\n") 
        } 
         
      } 
      } 
      cat("\\vspace*{1.4cm}\n") 
       
    } 
  } 
   
  # FIM TABELA 
