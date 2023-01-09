    # INICIO TABELA 
     
    cat("\\vspace*{-1cm}\n") 
     
    cat("\\noindent\\begin{longtable}[c]{m{3cm}m{9cm}m{5cm}}\n") 
    cat("\\rowcolor{myblack}\n") 
 
    cat("\\rowcolor{myblack}\n") 
    cat("\\multicolumn{2}{L{14.3cm}}{\\textcolor{white} {\\footnotesize \\textbf{PROGRAMA ", 
        programa[, paste0(formatC(PROGRAMA_COD, width = 3, flag = "0"), " - ", PROGRAMA_DESC)], 
        "}}} &\n") 
 
    cat("\\multicolumn{1}{R{4cm}}{\\textcolor{white} {\\footnotesize \\textbf{", 
        programa[, SETOR], "}}} \\\\\n") 
 
    cat("\\multicolumn{1}{L{3cm}}{ÓRGÃO: } & \\multicolumn{2}{L{14.5cm}}{", 
        programa[, paste0(formatC(ORGAO_COD, width = 5, flag = "0"), " - ", ORGAO_DESC)], "} \\\\\n") 
     
    cat("\\multicolumn{1}{L{3cm}}{OBJETIVO: } & \\multicolumn{2}{J{15cm}}{", programa[, OBJETIVO] , 
        "} \\Tstrut \\\\\n") 
     
    if(has_just_incl_excl){ 
      cat("\\multicolumn{1}{L{3cm}}{JUSTIFICATIVA: } & \\multicolumn{2}{J{15cm}}{", 
          programa[, JUSTIF_INC_EXC], "} \\\\\n") 
    } 
 
    cat("\\multicolumn{3}{c}{} \\\\\n") 
    cat("\\end{longtable}\n") 
 
    # FIM TABELA 
