# INICIO TABELA 
 
  require(data.table) 
  dir_ppag = gsub("(.+PPAG).*", "\\1", getwd()) 
  source(paste0(dir_ppag, "/config/funcoes.R")) 
   
  acoes_planejamento = ler_csv(paste0(dir_ppag, "/data/acoes_planejamento.csv")) 
                                
  acoes_planejamento = acoes_planejamento[IAG_COD==1, list(ACAO_COD, ACAO_DESC)][order(ACAO_COD)] 
   
  nivel_cinza = 30 
   
  cat("\\renewcommand*{\\arraystretch}{1.2}\n") 
  cat("\\newgeometry{left=3pt,right=3pt, top=1cm}\n") 
  cat("\\fonteOito\n") 
   
  cat("\\noindent\\begin{longtable}[c]{m{1cm}m{15cm}}\n") 
   
  cat("\\rowcolor{vermelhoTitulo}\n") 
  cat("\\multicolumn{2}{c}{ \\textcolor{white} {\\footnotesize \\textbf{", 
      "RELAÇÃO DE AÇÕES DE ACOMPANHAMENTO INTENSIVO}}} \\\\\n") 
  cat("\\multicolumn{2}{c}{ } \\\\\n") 
  cat("\\rowcolor{gray!",nivel_cinza,"}\n", sep="") 
  cat("\\multicolumn{1}{L{1cm}}{\\textbf{CÓDIGO}} & \\multicolumn{1}{L{15cm}}{\\textbf{NOME DA AÇÃO}} \\\\\n") 
   
  cat("\\endfirsthead\n") 
   
  cat("\\rowcolor{vermelhoTitulo}\n") 
  cat("\\multicolumn{2}{c}{ \\textcolor{white} {\\footnotesize \\textbf{", 
      "RELAÇÃO DE AÇÕES DE ACOMPANHAMENTO INTENSIVO}}} \\\\\n") 
  cat("\\multicolumn{2}{c}{ } \\\\\n") 
  cat("\\rowcolor{gray!",nivel_cinza,"}\n", sep="") 
  cat("\\multicolumn{1}{L{1cm}}{\\textbf{CÓDIGO}} & \\multicolumn{1}{L{15cm}}{\\textbf{NOME DA AÇÃO}} \\\\\n") 
   
  cat("\\endhead\n") 
  cat("\\endfoot\n") 
  cat("\\endlastfoot\n") 
 
  for(i in 1:nrow(acoes_planejamento)){ 
    cat("\\multicolumn{1}{L{1cm}}{", acoes_planejamento[i, ACAO_COD],  
        "} & \\multicolumn{1}{L{15cm}}{",acoes_planejamento[i, ACAO_DESC], "} \\\\\n") 
  } 
   
  cat("\\end{longtable}\n") 
     
  # FIM TABELA 
