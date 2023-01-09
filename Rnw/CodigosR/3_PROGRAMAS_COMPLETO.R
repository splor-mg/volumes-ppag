  # INICIO TABELA 
   
  suppressWarnings(suppressMessages(require(data.table))) 
  suppressWarnings(suppressMessages(require(dplyr))) 
  dir_ppag = gsub("(.+PPAG).*", "\\1", getwd()) 
  dir_codigosR = paste0(dir_ppag, "/Rnw/CodigosR") 
  source(paste0(dir_ppag, "/config/funcoes.R")) 
   
  sumario = ler_csv(paste0(dir_ppag, "/data/sumario_v3.csv")) 
   
  programa_planejamento = ler_csv(paste0(dir_ppag, "/data/programa_planejamento.csv"))  
  indicadores_planejamento = ler_csv(paste0(dir_ppag, "/data/indicadores_planejamento.csv")) 
  valores_programa = ler_csv(paste0(dir_ppag, "/data/valores_programa.csv")) 
  acoes_planejamento = ler_csv(paste0(dir_ppag, "/data/acoes_planejamento.csv")) 
  acao_territorios = ler_csv(paste0(dir_ppag, "/data/acao_territorios.csv")) 
   
  anos = sort(as.numeric(gsub("VL_QDD_(\\d{4})", "\\1",  
                              names(valores_programa)[grepl("^VL", names(valores_programa))]))) 
  eixos_considerados = c() 
   
  # ref = acoes_planejamento %>% select(PROGRAMA_COD, IAG_COD) %>% unique() 
  # sumario = sumario %>% left_join(ref) %>% filter(IAG_COD==1) %>% as.data.table() 
     
   
for(j in 1:nrow(sumario)){ 
    #j=190 # COD_PROGRAMA = 701 
    COD_AREA_TEMATICA = sumario[j, AREA_TEMATICA_COD] 
    COD_PROGRAMA = sumario[j, PROGRAMA_COD] 
     
    if(!sumario[j, AREA_TEMATICA_DESC] %in% eixos_considerados){ 
     
      # cat("\\ifthispageodd{ }{\\afterpage{\\null\\thispagestyle{empty}\\newpage}}\n") 
     
      cat("\\restoregeometry\n") 
      cat("\\vspace*{8cm}\n") 
      cat("\\phantomsection\n") 
      cat("\\addcontentsline{toc}{section}{", sumario[j, AREA_TEMATICA_DESC],"}\n") 
      cat("\\centering \\huge {\\textbf{", sumario[j, AREA_TEMATICA_DESC] ,"}}\n") 
      # cat("\\afterpage{\\null\\thispagestyle{empty}\\newpage}\n") 
      cat("\\newpage\n") 
     
      eixos_considerados = c(eixos_considerados, sumario[j, AREA_TEMATICA_DESC]) 
    } 
     
    cat("\\newgeometry{left=3pt,right=3pt, top=1cm}\n") 
    cat("\\setlength{\\tabcolsep}{2.5pt}\n") 
    cat("\\color{myblack}\n") 
    cat("\\centering\n") 
    cat("\\fonteOito\n") 
    cat("\\vspace*{-0.5cm}\n") 
     
    cat("\\begin{center}\n") 
    cat("\\textbf{\\footnotesize Programas e Ações por Área Temática} \\\\\n", 
        programa_planejamento[PROGRAMA_COD==COD_PROGRAMA & AREA_TEMATICA_COD==COD_AREA_TEMATICA, unique1(AREA_TEMATICA_DESC)]) 
    cat("\\end{center}\n") 
    cat("\\vspace*{-0.5cm}\n") 
     
    source(paste0(dir_codigosR, "/PROGRAMAS.R"), encoding = "UTF-8") 
     
    cat("\\addcontentsline{toc}{subsection}{", 
        paste(formatC(COD_PROGRAMA, width = 4, flag = "0"),  
              programa_planejamento[PROGRAMA_COD==COD_PROGRAMA & AREA_TEMATICA_COD==COD_AREA_TEMATICA, unique1(PROGRAMA_DESC)]),"}\n") 
     
     
    cat("\\vspace*{-0.3cm}\n") 
    source(paste0(dir_codigosR, "/INDICADORES.R"), encoding = "UTF-8") 
    cat("\\vspace*{-0.5cm}\n") 
    source(paste0(dir_codigosR, "/VALOR_PROGRAMAS.R"), encoding = "UTF-8") 
     
     
    cat("\\newpage\n") 
     
    uo_lista = acoes_planejamento[AREA_TEMATICA_COD==COD_AREA_TEMATICA & PROGRAMA_COD==COD_PROGRAMA, sort(unique(UO_COD))] 
     
    for(uo in uo_lista){ 
       
      cat("\\clearpage\n") 
      cat("\\begin{center}\n") 
      cat("\\textbf{\\footnotesize Programas e Ações por Área Temática} \\\\\n",  
          acoes_planejamento[PROGRAMA_COD==COD_PROGRAMA & AREA_TEMATICA_COD==COD_AREA_TEMATICA, toupper(unique1(AREA_TEMATICA_DESC))])  
      cat("\\end{center}\n")  
      #cat("\\vspace*{-0.5cm}\n")    
       
      cat(gera_box_titulo(paste(uo, acoes_planejamento[UO_COD==uo, unique1(UO_DESC)], sep=" - "), width="18",  
                        cor_de_fundo = "vermelhoTitulo")) 
     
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
    } 
    cat("\\afterpage{\\clearpage}\n") 
    cat("\\newpage\n") 
  } 
   
  # FIM TABELA 
