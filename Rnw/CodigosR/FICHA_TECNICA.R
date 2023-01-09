  # INICIO TABELA 
   
  cat("\\restoregeometry\n") 
  cat("\\phantomsection\n") 
  cat("\\addcontentsline{toc}{section}{FICHA TÉCNICA}\n") 
  cat("\\newgeometry{top=3cm, left=5cm,right=5cm,}\n") 
  cat("\\begin{center}\n") 
   
  cat("\\thispagestyle{plain}\n") 
 
  ficha_tecnica = data.table(readxl::read_excel(paste0(dir_ppag, "/bancos/!PERMANENTE_ficha_tecnica.xlsx"), sheet=1)) 
  ficha_tecnica = ficha_tecnica[order(ordem)] 
 
  for(i in 1:nrow(ficha_tecnica)){ 
    cat("\\fontsize{13pt}{18pt}\\selectfont {\\textbf{", ficha_tecnica[i, servidor], "}} \\\\\n") 
    cat("\\fontsize{13pt}{18pt}\\selectfont {", ficha_tecnica[i, cargo], "} \\\\\n") 
    cat("\\vspace*{1.5em}\n") 
  } 
  cat("\\end{center}\n") 
   
  # FIM TABELA 
