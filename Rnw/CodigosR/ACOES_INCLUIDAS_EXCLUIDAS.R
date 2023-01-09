    # INICIO TABELA 
     
    acao_programa = acoes[PROGRAMA_COD==COD_PROGRAMA, ] 
     
    lista_uos = sort(acao_programa[PROGRAMA_COD==COD_PROGRAMA, unique(UO_COD)]) 
     
    for(uo in lista_uos){ 
       
      acao_programa_uo = acao_programa[UO_COD==uo, ] 
       
      lista_acoes = sort(acao_programa_uo[, unique(ACAO_COD)]) 
       
      cat("\\colorbox{gray!70}{\\begin{minipage}[t]{18cm}\\centering{ \\textcolor{white}{ \\footnotesize{\\textbf{", 
          acao_programa_uo[, paste0(formatC(unique1(UO_COD), width = 5, flag = "0"), " - ", unique1(UO_DESC))], 
          "}}}} \\end{minipage}}\n", sep="") 
       
      cat("\\vspace*{-0.7cm}\n") 
       
      for(acao_codigo in lista_acoes){ 
       
        acao = acao_programa_uo[ACAO_COD==acao_codigo, ] 
         
        cat("\\begin{figure}[H]\n") 
        cat("\\fonteOito\n")   
         
        cat("\\noindent\\begin{longtable}[c]{m{3cm}m{9cm}m{5cm}}\n") 
        cat("\\rowcolor{gray!50}\n") 
         
        cat("\\multicolumn{3}{L{18cm}}{\\scriptsize \\textbf{", 
            acao[, paste0(unique1(ACAO_COD), " - ", unique1(ACAO_DESC))], "}} \\\\\n", sep="") 
 
        cat("\\multicolumn{1}{L{3cm}}{\\hspace{0.5cm} FINALIDADE: } & \\multicolumn{2}{J{14.5cm}}{", 
            acao[, unique1(FINALIDADE)], "} \\\\\n") 
 
        cat("\\multicolumn{1}{L{3cm}}{\\hspace{0.5cm} JUSTIFICATIVA: } & \\multicolumn{2}{L{14.5cm}}{", 
            acao[, unique1(JUSTIFICATIVA)], "} \\\\\n") 
         
        cat("\\end{longtable}\n") 
        cat("\\end{figure}\n") 
        cat("\\vspace*{-1.4cm}\n") 
      } 
 
      cat("\\vspace*{1.4cm}\n") 
 
    } 
     
    # FIM TABELA 
