        # INICIO TABELA 
         
        if(nrow(acao_territorios[ACAO_COD==acao_cod & UO_COD==uo, ])>0){ 
           
          acao = acoes_planejamento[AREA_TEMATICA_COD==COD_AREA_TEMATICA &  
                                      PROGRAMA_COD==COD_PROGRAMA &  
                                      ACAO_COD==acao_cod &  
                                      UO_COD==uo,] 
         
          cat("\\renewcommand*{\\arraystretch}{1.3}\n") 
          cat("\\noindent\\begin{longtable}[hc]{m{0.5cm}m{3cm}m{15cm}}\n") 
 
           
          cat("\\rowcolor{vermelhoTitulo}\n") 
          cat("\\multicolumn{3}{L{18cm}}{ \\textcolor{white} {\\footnotesize \\textbf{AÇÃO :",  
              acao[, unique1(paste0(ACAO_COD, " - ", ACAO_DESC ))],"}}} \\\\\n") 
       
          cat("\\rowcolor{vermelhoTitulo}\n") 
  
          cat("\\multicolumn{3}{R{18cm}}{\\textcolor{white} {\\textbf{IAG :", acao[, unique1(IAG_DESC)],"}}} \\\\\n") 
           
          # # Apenas ações estratégicas tem tema estrategico/projeto estrategico 
          # cat("\\rowcolor{vermelhoTitulo}\n") 
          # cat("\\multicolumn{3}{R{18cm}}{\\textcolor{white} {\\textbf{TEMA ESTRATÉGICO:",  
          #     acao[IAG_COD==1, unique1(TEMA_ESTRATEGICO)],"}}} \\\\\n") 
           
          if(all(acao$IAG_COD==1)) { 
             
            cat("\\rowcolor{vermelhoTitulo}\n") 
            cat("\\multicolumn{3}{R{18cm}}{\\textcolor{white} {\\textbf{PROJETO ESTRATÉGICO:",  
                acao[IAG_COD==1, unique1(PROJETO_ESTRATEGICO)],"}}} \\\\\n") 
          } 
           
          cat("\\multicolumn{1}{L{3cm}}{\\textbf{UNIDADE RESPONSÁVEL:}} & \n") 
          cat("\\multicolumn{2}{L{15cm}}{",acao[, unique1(paste0(UO_COD, " - ", UO_DESC ))],"} \\\\\n") 
  
          cat("\\multicolumn{1}{L{3cm}}{\\textbf{FINALIDADE: }} & \n") 
          cat("\\multicolumn{2}{J{14.8cm}}{",acao[, unique1(ACAO_FINALIDADE)],"} \\\\\n") 
  
          cat("\\multicolumn{1}{L{3cm}}{\\textbf{PRODUTO:}} & \n") 
          cat("\\multicolumn{1}{L{5cm}}{", acao[, unique1(PRODUTO)],  
              "} & \\multicolumn{1}{R{9cm}}{\\textbf{UNIDADE DE MEDIDA:}", acao[, unique1(UNID_MEDIDA_PRODUTO)], 
              "} \\\\\n") 
 
          cat("\\multicolumn{1}{L{3cm}}{\\textbf{PÚBLICO-ALVO:}} &  \n") 
          cat("\\multicolumn{2}{L{15cm}}{", acao[, unique1(PUBLICO_ALVO)], "} \\\\\n") 
 
          cat("\\end{longtable}\n") 
         
        } 
         
        # FIM TABELA 
