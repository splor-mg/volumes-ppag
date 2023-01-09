        # INICIO TABELA 
         
        cat("\\begin{figure}[H]\n") 
        cat("\\fonteOito\n")   
         
        cat("\\noindent\\begin{longtable}[c]{m{3cm}m{9cm}m{5cm}}\n") 
        cat("\\rowcolor{gray!50}\n") 
         
        cat("\\multicolumn{3}{L{18cm}}{\\scriptsize \\textbf{", 
            acao[, paste0(unique1(ACAO_COD), " - ", unique1(ACAO_DESC))], "}} \\\\\n", sep="") 
 
        cat("\\multicolumn{1}{L{3cm}}{\\hspace{0.5cm} FINALIDADE: } & \\multicolumn{2}{J{14.5cm}}{", 
            acao[, unique1(FINALIDADE)], "} \\\\\n") 
 
        cat("\\multicolumn{1}{L{3cm}}{\\hspace{0.5cm} JUSTIFICATIVA: } & \\multicolumn{2}{J{14.5cm}}{", 
            acao[, unique1(JUSTIFICATIVA)], "} \\\\\n") 
         
        cat("\\end{longtable}\n") 
        cat("\\end{figure}\n") 
        cat("\\vspace*{-1.4cm}\n") 
         
        # FIM TABELA 
