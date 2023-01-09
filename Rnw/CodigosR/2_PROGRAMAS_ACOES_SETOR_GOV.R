  # INICIO TABELA 
   
  sumario = ler_csv(paste0(dir_ppag, "/data/sumario_v2.csv")) 
   
  programa_planejamento = ler_csv(paste0(dir_ppag, "/data/programa_planejamento.csv"))  
  indicadores_planejamento = ler_csv(paste0(dir_ppag, "/data/indicadores_planejamento.csv")) 
  valores_programa = ler_csv(paste0(dir_ppag, "/data/valores_programa.csv")) 
  acoes_planejamento = ler_csv(paste0(dir_ppag, "/data/acoes_planejamento.csv")) 
  acao_territorios = ler_csv(paste0(dir_ppag, "/data/acao_territorios.csv")) 
   
  anos = sort(as.numeric(gsub("VL_QDD_(\\d{4})", "\\1",  
                              names(valores_programa)[grepl("^VL", names(valores_programa))]))) 
   
  setores_considerados = c() 
   
  # ref = acoes_planejamento %>% select(PROGRAMA_COD, IAG_COD) %>% unique() 
  # sumario = sumario %>% left_join(ref) %>% filter(IAG_COD==1) %>% as.data.table() 
   
  for(j in 1:nrow(sumario)){ 
 
    SETOR = sumario[j, SETOR_DE_GOVERNO] 
    uo = sumario[j, UO_COD] 
     
    if(!SETOR %in% setores_considerados){ 
       
      cat(gera_cabecalho_prog_acoes_setor(SETOR)) 
      source(paste0(dir_codigosR, "/2_CONTRA_CAPA_SETOR_UO.R"), encoding = "UTF-8") 
       
    } 
 
    lista_programas = sort(acoes_planejamento[UO_COD==uo, unique(PROGRAMA_COD)]) 
 
    cat("\\newgeometry{left=3pt,right=3pt, top=2cm}\n") 
    cat("\\setlength{\\tabcolsep}{2.5pt}\n") 
    cat("\\color{myblack}\n") 
    cat("\\centering\n") 
    cat("\\fonteOito\n") 
     
   # cat("\\vspace*{-1cm}\n") 
 
    cat("\\addcontentsline{toc}{subsection}{", 
        paste(formatC(uo, width = 5, flag = "0"), 
              sumario[UO_COD==uo, unique1(UO_DESC)]),"}\n") 
     
    cat(gera_box_titulo(paste(uo, sumario[UO_COD==uo, unique1(UO_DESC)], sep=" - "), width="18.5",  
                        cor_de_fundo = "vermelhoTitulo")) 
     
    cat("\\pagestyle{prog_acoes_setor}\n") 
     
    for(COD_PROGRAMA in lista_programas){ 
      COD_AREA_TEMATICA = programa_planejamento[PROGRAMA_COD==COD_PROGRAMA, unique1(AREA_TEMATICA_COD)] 
 
      source(paste0(dir_codigosR, "/PROGRAMAS.R"), encoding = "UTF-8") 
      cat("\\vspace*{-0.3cm}\n") 
      source(paste0(dir_codigosR, "/INDICADORES.R"), encoding = "UTF-8") 
      cat("\\vspace*{-0.5cm}\n") 
      source(paste0(dir_codigosR, "/VALOR_PROGRAMAS.R"), encoding = "UTF-8") 
      cat("\\vspace*{-0.5cm}\n") 
 
      acoes_lista = acoes_planejamento[AREA_TEMATICA_COD==COD_AREA_TEMATICA & PROGRAMA_COD==COD_PROGRAMA & UO_COD==uo, 
                                       sort(unique(ACAO_COD))] 
 
      for(acao_cod in acoes_lista){ 
 
        cat("\\begin{figure}[H]\n") 
        cat("\\fonteOito\n") 
        source(paste0(dir_codigosR, "/ACAO_DESC.R"), encoding = "UTF-8") 
        cat("\\vspace*{-0.5cm}\n") 
        source(paste0(dir_codigosR, "/ACAO_TERRITORIOS.R"), encoding = "UTF-8") 
        cat("\\end{figure}\n") 
 
      } 
 
      cat("\\afterpage{\\clearpage}\n") 
      cat("\\newpage\n") 
     } 
 
    } 
   
  # FIM TABELA 
