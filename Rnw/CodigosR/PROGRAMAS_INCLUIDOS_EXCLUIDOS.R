    # INICIO TABELA 
    cat("\\noindent\\begin{longtable}[c]{m{3cm}m{9cm}m{5cm}}\n") 
    cat("\\rowcolor{myblack}\n") 
   
    cat("\\multicolumn{3}{C{18cm}}{ \\textcolor{white} {\\normalsize \\textbf{REVISÃO DO PLANO PLURIANUAL DE AÇÃO GOVERNAMENTAL ", 
      ano_periodo, " - Exercício ", ano_exercicio, "}}} \\Tstrut \\\\\n") 
   
    cat("\\rowcolor{myblack}\n") 
    cat("\\multicolumn{3}{c}{ \\textcolor{white} {\\normalsize \\textbf{PROGRAMAS ", TIPO_PROGRAMA ,"}}} \\Bstrut \\\\\n") 
    cat("\\rowcolor{myblack}\n") 
    cat("\\multicolumn{2}{L{14cm}}{\\textcolor{white} {\\footnotesize \\textbf{PROGRAMA ",  
        programa[, paste0(formatC(PROGRAMA_COD, width = 3, flag = "0"), " - ", PROGRAMA_DESC)], "}}} &\n")  
   
    cat("\\multicolumn{1}{r}{\\textcolor{white} {\\footnotesize \\textbf{", programa[, SETOR], "}}} \\\\\n") 
 
    cat("\\multicolumn{1}{L{3cm}}{OBJETIVO: } & \\multicolumn{2}{J{14.5cm}}{", programa[, OBJETIVO] , 
        "} \\Tstrut \\\\\n") 
 
    cat("\\multicolumn{1}{L{3cm}}{ÓRGÃO: } & \\multicolumn{2}{L{14.5cm}}{",  
        programa[, paste0(formatC(ORGAO_COD, width = 5, flag = "0"), " - ", ORGAO_DESC)], "} \\\\\n") 
 
    cat("\\multicolumn{1}{L{3cm}}{JUSTIFICATIVA: } & \\multicolumn{2}{J{14.5cm}}{",  
        programa[, JUSTIF_INC_EXC], "} \\\\\n") 
 
    cat("\\multicolumn{3}{c}{} \\\\\n") 
    cat("\\rowcolor{gray!80}\n") 
    cat("\\multicolumn{3}{c}{ \\textcolor{white} {\\footnotesize \\textbf{AÇÕES}}} \\\\\n") 
 
    cat("\\end{longtable}\n") 
     
    # FIM TABELA 
