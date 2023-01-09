    # INICIO TABELA 
    
    indicadores = indicadores_planejamento[PROGRAMA_COD==COD_PROGRAMA, ] 
     
    if(nrow(indicadores)>0){ 
       
      cat("\\renewcommand*{\\arraystretch}{1.3}\n") 
      cat("\\vspace*{-0.5cm}\n") 
      cat("\\setlength{\\arrayrulewidth}{1pt}\n") 
      cat("\\noindent\\begin{longtable}[c]{m{6.8cm}|m{2cm}|m{2cm}|m{1.5cm}|m{1.5cm}|m{1.5cm}|m{1.5cm}}\n") 
       
      cat("\\arrayrulecolor{white}\n") 
      cat("\\rowcolor{gray!40}\n") 
     
      cat("\\multicolumn{1}{C{6.8cm}|}{\\textbf{\\scriptsize INDICADOR(ES) DO PROGRAMA}} & \n") 
      cat("\\multicolumn{2}{C{4.01cm}|}{\\textbf{\\scriptsize ÍNDICE DE REFERÊNCIA}} & ", 
          "\\multicolumn{4}{c|}{\\textbf{\\scriptsize METAS}} \\\\\n", sep="") 
       
      cat("\\multicolumn{1}{C{6.8cm}|}{\\cellcolor{gray!40}} & \\multicolumn{6}{c}{} \\\\ [-11pt] \n") 
       
      inicio_cabecalho = c("\\multicolumn{1}{C{6.8cm}|}{\\textbf{(UNIDADE DE MEDIDA)}} &", 
                           "\\multicolumn{1}{C{2cm}|}{\\textbf{DATA DE APURAÇÃO}} &", 
                           "\\multicolumn{1}{C{1.82cm}|}{\\textbf{ÍNDICE}} &") 
       
      fim_cabecalho = paste(lapply(anos, function(x){ 
       
        paste0("\\multicolumn{1}{R{1.5cm}|}{\\textbf{\\scriptsize ", x,"}} & ") 
       
        }), collapse="\n") 
     
      cabecalho = paste(c(inicio_cabecalho, fim_cabecalho), collapse="\n") 
       
      cat("\\rowcolor{gray!40}\n") 
      cat(gsub("(.+) *& *$", "\\1", cabecalho), "\\\\\n") 
      cat("\\endfirsthead\n") 
      cat("\\rowcolor{gray!40}\n") 
      cat(gsub("(.+) *& *$", "\\1", cabecalho), "\\\\\n") 
      cat("\\endhead\n") 
      cat("\\endfoot\n") 
      cat("\\endlastfoot\n") 
       
    for(i in 1:nrow(indicadores)){ 
   
      ind_unid_medida = paste0("\\multicolumn{1}{L{6cm}}{", indicadores[i, paste0(INDICADOR, " (", UNID_MEDIDA,")")],"} &") 
      data = paste0("\\multicolumn{1}{C{2cm}}{", indicadores[i, DATA_APURACAO], "} &") 
      indice_ref = paste0("\\multicolumn{1}{C{1.5cm}}{", indicadores[i, INDICE_REF], "} &") 
  
      vl_indicador = paste0(lapply(unlist(indicadores[i, paste0("VL_PREVISTO_", anos), with=F], use.names = F),  
                                  function(x){paste0("\\multicolumn{1}{R{1.5cm}}{", x, "} &") 
                                    }), collapse = "\n") 
   
      indicador = paste(c(ind_unid_medida, data, indice_ref, vl_indicador), collapse="\n") 
   
      cat(gsub("(.+) *& *$", "\\1", indicador), "\\\\\n") 
   
      } 
  
    cat("\\end{longtable}\n") 
    } 
     
    # FIM TABELA 
