suppressWarnings(suppressMessages(require(data.table))); suppressWarnings(suppressMessages(require(readxl)))

mergeDT <- function(x,y, ...) {
  
  # ========================================================
  # Realiza o merge segundo os parâmetros da função merge()
  # apresentando uma estatistica de quais observacoes
  # residem apenas no banco x, quais apenas no banco y
  # e quais apresentam correspondência em ambos os bancos.
  # ========================================================
  
  x = data.table(x)
  y = data.table(y)
  x[, merge1 := 1]
  y[, merge2 := 2]
  
  novobanco <- merge(x, y, ...)
  
  novobanco[is.na(merge1), merge1:=0]
  novobanco[is.na(merge2), merge2:=0]
  novobanco[, merge3:= merge1 + merge2]
  
  novobanco[,merge :="Em ambos os bancos"]
  novobanco[merge3==1, merge := "Apenas no Banco X"]
  novobanco[merge3==2, merge := "Apenas no Banco Y"]
  
  novobanco[, c("merge1", "merge2", "merge3"):=NULL]
  #print(table(novobanco$merge))
  
  return(novobanco)
}

Moda <- function(x) {
  # =====================================================
  # Apresenta o valor com maior frequência de um vetor
  # =====================================================
  ux <- unique(x)
  ux[which.max(tabulate(match(x, ux)))]
}

getCodigoR = function(input, output){
  
  # ===========================================================================
  # Copia todo o script entre INICIO TABELA e FIM TABELA dos arquivos .Rnw
  #
  # - Motivação:
  # Escrever scripts individuais por tabela, e esses
  # códigos serem utilizados na geração do relatório final
  # ===========================================================================
  
  script = readLines(input, warn=FALSE)  
  inicio_cod = which(grepl("# *INICIO *TABELA", script))
  fim_cod = which(grepl("# *FIM *TABELA", script))
  
  dir.create(output, showWarnings = FALSE)
  
  if(length(fim_cod)==0 | length(inicio_cod)==0){
    
    print(paste("length(fim_cod):", length(fim_cod), 
                "--length(inicio_cod):", length(inicio_cod), "Revisar o script .Rnw"))
  }
  
  sink(paste(output,"/", gsub(".+/(.+)\\.Rnw", "\\1",input, ignore.case = T),".R", sep=""))
  
  retiraLinhasSweave = function(texto){
    return(gsub("^ *(<<|@|%).*", "", texto))
    }
  
  for(i in inicio_cod:fim_cod){
    cat(retiraLinhasSweave(script[i]), "\n")
  }
  
  sink()
  #print(paste("Codigo R salvo em ", output))
}


unique1 = function(x){
  
  # ===========================================================================
  # Em diversas visualizações de em .Rnw é utilizado unique com a expectativa
  # de aparecer apenas um valor. Essa função faz o teste e retorna um warning
  # em caso negativo
  # ===========================================================================
  
  y = unique(x)
  
  if(length(y)>1){
    warning("Em unique1()\n:Expectativa era que unique(...) retornasse apenas um valor, mas retornou:\n", 
            paste(y, collapse = "\n"), immediate. = TRUE)
  }
  
  return(y)
}


aplicaNegrito = function(texto){
  # =====================================================
  # Aplica negrito em qualquer tipo de texto no latex
  # =====================================================
  
  return(paste("\\textbf{ ", texto, " }", sep=""))
}


ler_csv = function(caminho){
  
  # Função para abrir os bancos csv já tratados em data
  
  return(data.table(read.csv2(caminho, header = T, stringsAsFactors = F, )))
  
}


is_outros_poderes = function(base){
  
  # Cria vetor TRUE ou FALSE para identificar as UO's de Outros Poderes

  base$OUTROS_PODERES = 2
  base[UO_COD %in% c(1011, 2361, 4121, 1031, 
                     4031, 1051, 1091, 4441, 
                     4451, 1021, 1441), OUTROS_PODERES:=1]
  
  return(base$OUTROS_PODERES)
}


contra_capa_titulo = function(msg, tipo="section"){

# pagina_impar = "\\ifthispageodd{ }{\\afterpage{\\null\\thispagestyle{empty}\\newpage}}"
  limpa_formato_pag = "\\restoregeometry"
  tema = "\\thispagestyle{plain}"
  inicia_metade_pag = "\\vspace*{8cm}"
  aparece_sumario = paste0("\\phantomsection\n \\addcontentsline{toc}{", tipo ,"}{", msg ,"}")
  titulo_pag = paste0("\\centering{\\huge{{\\textbf{", msg ,"}}}}")
  cria_pag_em_branco = "\\newpage" #"\\afterpage{\\null\\thispagestyle{empty}\\newpage}"
  
  return(paste(c(#pagina_impar, 
                 limpa_formato_pag, tema, inicia_metade_pag,
                 aparece_sumario, titulo_pag, cria_pag_em_branco), collapse="\n"))

}

gera_box_titulo = function(msg, width="18",  cor_de_fundo){
  
  # =================================================================
  # Gera Box de títulos para V2. Ex.: "Ações" em Progrmas Excluidos
  # =================================================================
  
  return(paste0("\\centering \\colorbox{", cor_de_fundo, 
               "}{\\begin{minipage}[c]{", width,"cm} \\centering  \\textcolor{white}{ \\footnotesize{\\textbf{",
               msg, "}}} \\end{minipage}}\n"))
  
}


gera_cabecalho_progrmas_excl_incl = function(nome_stilo, msg, ano_periodo, ano_exercicio){
  
  cabecalho = paste("\\centering{ \\colorbox{myblack}{\\begin{minipage}[c]{18.5cm} \\centering  \\textcolor{white}{", 
                    "\\normalsize {\\textbf{REVISÃO DO PLANO PLURIANUAL DE AÇÃO GOVERNAMENTAL ", ano_periodo, 
                    " - Exercício ", ano_exercicio, " \\newline ", msg, 
                    "}}} \\end{minipage}}}\n", sep="")
  
  return(paste0("\\renewcommand{\\headrulewidth}{0pt}\n",
                "\\fancypagestyle{", nome_stilo, "}{\n", "\\fancyhead{ ", cabecalho,"}\n", "}\n"))
}

gera_cabecalho_prog_acoes_setor = function(SETOR){
  
  cabecalho = paste0("\\textbf{\\centering \\footnotesize Programas e Ações por Setor de Governo \\\\ ", 
                     SETOR , "}\n")
  
  return(paste0("\\renewcommand{\\headrulewidth}{0pt}\n",
                "\\fancypagestyle{prog_acoes_setor}{\n", 
                "\\fancyhead[CE,CO]{", cabecalho,"}\n", "}\n"))
}

ultimo_banco_modificado = function(caminho){
  
  # ===========================================================================================
  # Identifica entre o banco .txt e .xlsx para determinado prefixo, qual é o mais atual
  # Ex.: em bancos/localizadores_Todos_planejamento, qual é o arquivo mais atual:
  # bancos/localizadores_Todos_planejamento.txt ou bancos/localizadores_Todos_planejamento.xslx
  # ===========================================================================================
  
  diretorio = gsub("(.+)/([a-z_A-Z]*)$", "\\1", caminho)
  prefixo = gsub("(.+)/([a-z_A-Z]*)$", "\\2", caminho)
  
  arquivos = dir(diretorio)
  arquivos = arquivos[grepl(prefixo, arquivos)]
  
  if(length(arquivos)==0) warning("Não há nenhum banco para o argumento ", caminho, "\n")
  
  datas_modificacao = lapply(arquivos, function(x) file.mtime(paste0(diretorio, "/", x)))
  ultimo_modificado = arquivos[which.max(datas_modificacao)]
  
  return(paste0(diretorio, "/", ultimo_modificado))
  
}
