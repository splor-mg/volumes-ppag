    # INICIO TABELA 
     
    programa_no_territorio = programa_por_territorio[PROGRAMA_COD==COD_PROGRAMA & REGIAO_COD==COD_REGIAO, ] 
    valor_total_programa = valor_programa[PROGRAMA_COD==COD_PROGRAMA & grepl("^5.+", DESPESA), ] 
     
    if(nrow(valor_total_programa) > 0){ 
      cat("\\setlength{\\arrayrulewidth}{1pt}\n") 
      cat("\\renewcommand*{\\arraystretch}{1.3}\n") 
      cat("\\noindent\\begin{longtable}[c]{m{7cm}|m{2.5cm}|m{2.5cm}|m{2.5cm}|m{2.5cm}}\n") 
       
      cat("\\arrayrulecolor{white}\n") 
      cat("\\rowcolor{gray!",nivel_cinza,"}\n", sep="") 
      cat("\\multicolumn{5}{c}{{\\textbf{PARTICIPAÇÃO Da REGIÃO", programa_no_territorio[, unique1(REGIAO_DESC)], 
        "NO PROGRAMA}}} \\\\\n") 
       
      cat("\\hline\n") 
     
      inicio_cabecalho = "\\multicolumn{1}{L{7cm}|}{\\textbf{VALOR PREVISTO/ANO}} &" 
                            
      fim_cabecalho = paste(lapply(anos, function(x){ 
       
          paste0("\\multicolumn{1}{R{2.5cm}|}{\\textbf{\\scriptsize ", x," }} & ") 
       
        }), collapse="\n") 
     
      cabecalho = paste(c(inicio_cabecalho, fim_cabecalho), collapse="\n") 
       
      cat("\\rowcolor{gray!",nivel_cinza,"}\n", sep="") 
      cat(gsub("(.+) *& *$", "\\1", cabecalho), "\\\\\n") 
     
      # Linha Valor previsto no território 
      linha_vl_territorio_inicio = paste("\\multicolumn{1}{L{7cm}}{\\textbf{VALOR PREVISTO NA REGIÃO",  
                                         programa_no_territorio[, unique1(REGIAO_DESC)], "(R\\$)}} &") 
       
      vl_territorio = unlist(programa_no_territorio[, paste0("VL_PREVISAO.ORCAMENTARIA_", anos), with=F], use.names = F) 
       
      linha_vl_territorio_fim = paste0(lapply(vl_territorio, function(x){ 
        paste0("\\multicolumn{1}{R{2.5cm}}{", x, "} &") 
          }), collapse = "\n") 
       
      linha_vl_territorio = paste(c(linha_vl_territorio_inicio, linha_vl_territorio_fim), collapse="\n") 
       
      cat(gsub("(.+) *& *$", "\\1", linha_vl_territorio), "\\\\\n") 
       
      # Linha Valor previsto no programa 
      linha_vl_programa_inicio = "\\multicolumn{1}{L{7cm}}{\\textbf{VALOR PREVISTO NO PROGRAMA (R\\$)}} &" 
       
      vl_programa = unlist(valor_total_programa[, paste0("VL_QDD_", anos), with=F], use.names = F) 
       
      linha_vl_programa_fim = paste0(lapply(vl_programa, function(x){ 
        paste0("\\multicolumn{1}{R{2.5cm}}{", x, "} &") 
          }), collapse = "\n") 
       
      linha_vl_programa = paste(c(linha_vl_programa_inicio, linha_vl_programa_fim), collapse="\n") 
       
      cat(gsub("(.+) *& *$", "\\1", linha_vl_programa), "\\\\\n") 
       
      # Linha Valor previsto no programa para o território (%) 
      cat("\\rowcolor{gray!",nivel_cinza,"}\n", sep="") 
      linha_vl_percent_inicio = "\\multicolumn{1}{L{7cm}|}{\\textbf{VALOR PREVISTO NO PROGRAMA PARA A REGIÃO (\\%)}} &" 
       
      vl_percent = as.numeric(gsub("\\.", "", vl_territorio))*100 / as.numeric(gsub("\\.", "", vl_programa)) 
      vl_percent[is.nan(vl_percent)] = 0 
       
      if(min(vl_percent, na.rm=T) <= 0.01 & min(vl_percent, na.rm=T)>0){ 
        vl_percent = format(round(vl_percent, 3), decimal.mark = ",") 
      } else{ 
        vl_percent = format(round(vl_percent, 2), decimal.mark = ",") 
      } 
       
      linha_vl_percent_fim = paste0(lapply(vl_percent, function(x){ 
        paste0("\\multicolumn{1}{R{2.5cm}}{", x, "} &") 
          }), collapse = "\n") 
       
      linha_vl_percent = paste(c(linha_vl_percent_inicio, linha_vl_percent_fim), collapse="\n") 
       
      cat(gsub("(.+) *& *$", "\\1", linha_vl_percent), "\\\\\n") 
 
      cat("\\end{longtable}\n") 
     
      } 
       
    # FIM TABELA 
