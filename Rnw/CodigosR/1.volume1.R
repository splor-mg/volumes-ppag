  # INICIO TABELA 
 
  dir_ppag = gsub("(.+PPAG).*", "\\1", getwd()) 
  dir_latex = paste0(dir_ppag, "/Rnw") 
  dir_codigosR = paste0(dir_latex, "/CodigosR") 
 
  # Recortes dos arquivos Rnw para obter os códigos em R 
  source(paste0(dir_ppag, "/config/funcoes.R")) 
 
  sumario = ler_csv(paste0(dir_ppag, "/data/sumario_v1.csv")) 
  programa_planejamento = ler_csv(paste0(dir_ppag, "/data/programa_planejamento.csv")) 
  programa_por_territorio = ler_csv(paste0(dir_ppag, "/data/valor_programa_por_REGIAO.csv")) 
  valor_programa = ler_csv(paste0(dir_ppag, "/data/valores_programa.csv")) 
 
  anos = sort(as.numeric(gsub("VL_PREVISAO\\.ORCAMENTARIA_(\\d{4})", "\\1", 
                              names(programa_por_territorio)[grepl("^VL", names(programa_por_territorio))]))) 
 
  nivel_cinza = 30 
 
  terr_eixos_considerados = c() 
  territorios_considerados = c() 
 
  for(j in 1:nrow(sumario)){ 
    COD_PROGRAMA = sumario[j, PROGRAMA_COD] 
    COD_REGIAO = sumario[j, REGIAO_COD] 
    COD_AREA_TEMATICA = sumario[j, AREA_TEMATICA_COD] 
 
    if(!sumario[j, REGIAO_DESC] %in% territorios_considerados){ 
 
      # Página de título para o Território 
 
      #cat("\\ifthispageodd{ }{\\afterpage{\\null\\thispagestyle{empty}\\newpage}}\n") 
 
      cat("\\restoregeometry\n") 
      cat("\\vspace*{8cm}\n") 
      cat("\\phantomsection\n") 
      cat("\\addcontentsline{toc}{section}{REGIÃO", sumario[j, REGIAO_DESC],"}\n") 
      cat("\\centering \\huge {\\textbf{REGIÃO", sumario[j, REGIAO_DESC] ,"}}\n") 
      # cat("\\afterpage{\\null\\thispagestyle{empty}\\newpage}\n") 
      cat("\\newpage\n") 
 
      territorios_considerados = c(territorios_considerados, sumario[j, REGIAO_DESC]) 
    } 
 
    if(!sumario[j, paste0(AREA_TEMATICA_DESC, "_", REGIAO_DESC)] %in% terr_eixos_considerados){ 
 
      # Página de Título para o eixo 
 
      # cat("\\ifthispageodd{ }{\\afterpage{\\null\\thispagestyle{empty}\\newpage}}\n") 
 
      cat("\\restoregeometry\n") 
      cat("\\centering {\\textbf{\\Large REGIÃO", sumario[j,REGIAO_DESC] ,"}}\\\\\n") 
      cat("\\vspace*{8cm}\n") 
      cat("\\phantomsection\n") 
      cat("\\addcontentsline{toc}{subsection}{", sumario[j, AREA_TEMATICA_DESC],"}\n") 
      cat("\\centering \\huge {\\textbf{", sumario[j, AREA_TEMATICA_DESC] ,"}}\n") 
      # cat("\\afterpage{\\null\\thispagestyle{empty}\\newpage}\n") 
      cat("\\newpage\n") 
 
      terr_eixos_considerados = c(terr_eixos_considerados, sumario[j, paste0(AREA_TEMATICA_DESC, "_", REGIAO_DESC)]) 
    } 
 
    # Cabeçalho da página do Programa 
 
    cat("\\newgeometry{left=3pt,right=3pt, top=1cm}\n") 
    cat("\\setlength{\\tabcolsep}{2.5pt}\n") 
    cat("\\color{myblack}\n") 
    cat("\\centering\n") 
    cat("\\fonteOito\n") 
    cat("\\vspace*{-0.5cm}\n") 
 
    cat("\\begin{center}\n") 
    cat("\\textbf{\\footnotesize REGIÃO", sumario[j, REGIAO_DESC],"} \\\\\n") 
    cat("\\textbf{\\footnotesize ", sumario[j, AREA_TEMATICA_DESC],"} \\\\\n") 
    cat("\\end{center}\n") 
    cat("\\vspace*{-0.5cm}\n") 
 
    source(paste0(dir_codigosR, "/PROGRAMAS.R"), encoding = "UTF-8") 
 
    cat("\\vspace*{-0.5cm}\n") 
 
    cat("\\begin{figure}[H]\n") 
    cat("\\fonteOito\n") 
    source(paste0(dir_codigosR, "/PARTIC_TERRITORIO_PROGRAMA.R"), encoding = "UTF-8") 
    cat("\\end{figure}\n") 
 
    cat("\\afterpage{\\clearpage}\n") 
    cat("\\newpage\n") 
 
  } 
 
 
 
 
 
 
 
 
 
