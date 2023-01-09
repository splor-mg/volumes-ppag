      # INICIO TABELA 
     
      #cat("\\ifthispageodd{ }{\\afterpage{\\null\\thispagestyle{empty}\\newpage}}\n") 
      cat("\\restoregeometry\n") 
      cat("\\setlength{\\tabcolsep}{2.5pt}\n") 
      cat("\\newgeometry{left=3pt,right=3pt, top=1cm}\n") 
      cat("\\vspace*{6cm}\n") 
      cat("\\thispagestyle{plain}\n") 
       
      cat("\\renewcommand*{\\arraystretch}{1.5}\n") 
      cat("\\noindent\\begin{longtable}[c]{m{3cm}m{13cm}}\n") 
      cat("\\rowcolor{vermelhoTitulo}\n") 
      cat("\\multicolumn{2}{C{16.5cm}}{\\newline \\textcolor{white}", 
          "{\\textbf{ \\fontsize{15pt}{12pt}\\selectfont {", SETOR, "}}} \\newline} \\\\\n") 
       
      cat("\\multicolumn{2}{C{16.5cm}}{} \\\\\n") 
       
      lista_uos = sort(sumario[SETOR_DE_GOVERNO==SETOR, unique(UO_COD)]) 
       
      linhas_uos = lapply(lista_uos, function(x){ 
        paste0("\\multicolumn{1}{L{3cm}}{\\normalsize{", formatC(x, width = 5, flag = "0"), "}} & ", 
               "\\multicolumn{1}{J{13cm}}{\\normalsize{", sumario[UO_COD==x, unique1(UO_DESC)],  
               "}} \\\\") 
      }) 
       
      cat(paste0(linhas_uos, "\n", collapse = "\n")) 
       
      cat("\\end{longtable}\n") 
      cat("\\phantomsection\n\\addcontentsline{toc}{section}{", SETOR,"}\n") 
      cat("\\newpage\n") 
      setores_considerados = c(setores_considerados, SETOR) 
       
    # FIM TABELA 
