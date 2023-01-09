    # INICIO TABELA 
     
    valor_programa = valores_programa[PROGRAMA_COD==COD_PROGRAMA, ] 
     
    if(nrow(valor_programa)>0){ 
      cat("\\renewcommand*{\\arraystretch}{1.3}\n") 
      cat("\\setlength{\\arrayrulewidth}{1.2 pt}\n") 
      cat("\\noindent\\begin{longtable}[c]{m{7cm}|m{3cm}|m{3cm}|m{3cm}|m{3cm}}\n") 
       
      cat("\\arrayrulecolor{white}\n") 
      cat("\\rowcolor{gray!40}\n") 
     
      #=============================================================== 
      # Cabeçalho 
      inicio_cabecalho = "\\multicolumn{1}{L{5cm}}{\\textbf{\\scriptsize VALOR DO PROGRAMA NO ANO}} &" 
      fim_cabecalho = paste(lapply(anos,  
                                 function(x){paste0("\\multicolumn{1}{|R{3cm}}{\\textbf{\\scriptsize ", x,"}} & ") 
                                   }), collapse="\n") 
     
      cabecalho = paste(c(inicio_cabecalho, fim_cabecalho), collapse="\n") 
      cat(gsub("(.+) *& *$", "\\1", cabecalho), "\\\\\n") 
      cat("\\endfirsthead\n") 
      cat("\\rowcolor{gray!40}\n") 
      cat(gsub("(.+) *& *$", "\\1", cabecalho), "\\\\\n") 
      cat("\\endhead\n") 
      cat("\\endfoot\n") 
      cat("\\endlastfoot\n") 
      #=============================================================== 
     
     
      geraLinhas = function(linha_inicio, valores, is_total=F){ 
         
        if(is_total){ 
          valores = aplicaNegrito(valores)   
        } 
       
        parte_valores = paste(lapply(valores,  
                                  function(x){paste0("\\multicolumn{1}{|R{3cm}}{", x,"} &") 
                                    }), collapse="\n")   
        linha = paste(c(linha_inicio, parte_valores), collapse="\n") 
       
        return(paste0(gsub("(.+) *& *$", "\\1", linha), "\\\\\n")) 
      } 
     
      # Linha Orçamento Fiscal 
      orcamento_fiscal = valor_programa[grepl("^1.+", DESPESA), paste0("VL_QDD_",anos), with=F] 
      cat(geraLinhas("\\multicolumn{1}{L{5cm}}{ORÇAMENTO FISCAL} &", orcamento_fiscal)) 
     
      # Linha Despesa Corrente 
      despesa_corrente = valor_programa[grepl("^2.+", DESPESA), paste0("VL_QDD_",anos), with=F] 
      cat(geraLinhas("\\multicolumn{1}{L{5cm}}{\\hspace{10pt} Despesas correntes} &", despesa_corrente)) 
     
      # Linha Despesa de Capital 
      despesa_capital = valor_programa[grepl("^3.+", DESPESA), paste0("VL_QDD_",anos), with=F] 
      cat(geraLinhas("\\multicolumn{1}{L{5cm}}{\\hspace{10pt} Despesas de capital} &", despesa_capital)) 
     
      # Linha Orçamento das Empresas 
      orcamento_empresas = valor_programa[grepl("^4.+", DESPESA), paste0("VL_QDD_",anos), with=F] 
      cat(geraLinhas("\\multicolumn{1}{L{5cm}}{ORÇAMENTO DE INVESTIMENTO DAS EMPRESAS CONTROLADAS PELO ESTADO} &",  
                   orcamento_empresas)) 
     
      # Linha Total 
      cat("\\rowcolor{gray!40}\n") 
      total = valor_programa[grepl("^5.+", DESPESA), paste0("VL_QDD_",anos), with=F] 
      cat(geraLinhas("\\multicolumn{1}{L{5cm}}{\\textbf{TOTAL}} &", total, is_total=T)) 
 
      cat("\\end{longtable}\n") 
     
      } 
       
    # FIM TABELA 
