        # INICIO TABELA 
         
        acao = acao_territorios[AREA_TEMATICA_COD==COD_AREA_TEMATICA &  
                                  PROGRAMA_COD==COD_PROGRAMA &  
                                  ACAO_COD==acao_cod & UO_COD==uo,] 
         
         
        if(nrow(acao)>0){ 
         
          cat("\\renewcommand*{\\arraystretch}{1.2}\n") 
          cat("\\setlength{\\arrayrulewidth}{1pt}\n") 
           
          cat("\\noindent\\begin{longtable}[c]{", 
              "m{2.8cm}|m{1.7cm}|m{1.7cm}|m{1.7cm}|m{1.7cm}|m{1.7cm}|m{1.7cm}|m{1.7cm}|m{1.7cm}}\n", sep="") 
           
          cat("\\arrayrulecolor{white}\n") 
           
          cat("\\multicolumn{9}{c}{\\textbf{\\scriptsize METAS}} \\\\\n") 
          cat("\\multicolumn{9}{r}{(R\\$ 1,00)} \\\\\n") 
          cat("\\rowcolor{gray!40}\n") 
         
          inicio_cabecalho = "\\multicolumn{1}{C{2.81cm}}{\\textbf{\\scriptsize \\newline REGIÕES}} &" 
         
          fim_cabecalho = paste(lapply(anos, function(x){ 
            paste0("\\multicolumn{2}{|C{3.595cm}}{\\textbf{", x,"}} & ") 
            }), collapse="\n") 
     
          cabecalho = paste(c(inicio_cabecalho, fim_cabecalho), collapse="\n") 
       
          cat("\\rowcolor{gray!40}\n") 
          cat(gsub("(.+) *& *$", "\\1", cabecalho), "\\\\\n") 
           
          cat("\\multicolumn{1}{C{2.8cm}}{\\cellcolor{gray!40}} & \\multicolumn{8}{|c}{} \\\\ [-10pt] \n") 
           
          cat("\\rowcolor{gray!40}\n") 
           
          cabecalho2 = paste0("\\multicolumn{1}{|R{1.7cm}}{\\textbf{Físicas}} & ", 
                              "\\multicolumn{1}{|R{1.7cm}}{\\textbf{Financeira}} &") 
           
          cabecalho2_anos = paste0(rep(cabecalho2, 4), collapse = "\n") 
           
           
          cat("\\multicolumn{1}{C{2.8cm}}{} & ", gsub("(.+) *& *$", "\\1", cabecalho2_anos), "\\\\\n") 
           
          for(i in 1:nrow(acao)){ 
             
            acao_lista = as.list(acao[i, ]) 
           
            if(acao_lista[["REGIAO_DESC"]]=="TOTAL"){ 
              cat("\\rowcolor{gray!40}\n") 
              acao_lista = lapply(acao_lista, aplicaNegrito) 
            } 
   
            territorio = list(paste0("\\multicolumn{1}{R{2.8cm}|}{",aplicaNegrito(acao_lista[["REGIAO_DESC"]]),"} &"), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.FISICA_",anos[1])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.ORCAMENTARIA_",anos[1])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.FISICA_",anos[2])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.ORCAMENTARIA_",anos[2])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.FISICA_",anos[3])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.ORCAMENTARIA_",anos[3])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.FISICA_",anos[4])]],"} & "), 
                            paste0("\\multicolumn{1}{R{1.7cm}|}{", acao_lista[[paste0("VL_PREVISAO.ORCAMENTARIA_",anos[4])]], 
                                   "} \\\\\n" )) 
       
            cat(paste(territorio, collapse = "\n")) 
      } 
 
      cat("\\end{longtable}\n") 
        } 
       
      # FIM TABELA 
