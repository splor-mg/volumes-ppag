    # INICIO TABELA 
 
    programa = programa_planejamento[PROGRAMA_COD==COD_PROGRAMA & AREA_TEMATICA_COD==COD_AREA_TEMATICA, ] 
 
    cat("\\renewcommand*{\\arraystretch}{1.4}\n") 
    cat("\\noindent\\begin{longtable}[c]{m{0.2cm}m{0.2cm}m{3cm}m{15cm}}\n") 
 
    cat("\\rowcolor{vermelhoTitulo}\n") 
    cat("\\multicolumn{4}{L{18.5cm}}{ \\textcolor{white} {\\footnotesize \\textbf{PROGRAMA", 
        paste(formatC(programa[, unique1(PROGRAMA_COD)], width = 3, flag = "0"), 
              programa[, unique1(PROGRAMA_DESC)], sep=" - "), "}}} \\\\\n") 
 
    cat("\\rowcolor{vermelhoTitulo}\n") 
    cat("\\multicolumn{3}{L{3.5cm}}{\\textcolor{white} {\\textbf{PROGRAMA", 
        programa[, unique1(SETOR)], "}}} &  \n") 
 
    cat("\\multicolumn{1}{R{14.825cm}}{\\textcolor{white} {\\textbf{ÁREA TEMÁTICA: ", 
        programa[, unique1(AREA_TEMATICA_DESC)],"}}} \\\\\n") 
 
 
    cat("\\multicolumn{3}{l}{\\textbf{UNIDADE RESPONSÁVEL: }} & \n") 
 
    cat("\\multicolumn{1}{L{15cm}}{", 
        paste(programa[, unique1(UO_COD)], programa[, unique1(UO_DESC)], sep=" - "), "} \\Tstrut \\\\\n") 
 
    cat("\\multicolumn{3}{l}{\\textbf{OBJETIVO DO PROGRAMA: }} & \n") 
    cat("\\multicolumn{1}{J{14.3cm}}{", programa[, unique1(OBJETIVO)],"} \\\\\n") 
 
    cat("\\multicolumn{4}{l}{\\textbf{OBJETIVOS DE DESENVOLVIMENTO SUSTENTÁVEL}} \\\\\n") 
 
    obj_desenv_sustentavel = programa[, unique(OBJ_DESENV_SUSTENTAVEL)] 
    obj_desenv_sustentavel = obj_desenv_sustentavel[order(as.numeric(gsub("(\\d+).+", "\\1", obj_desenv_sustentavel)))] 
 
    cat(paste(lapply(obj_desenv_sustentavel, function(x) paste0("& \\multicolumn{3}{l}{", x, "} \\\\")), collapse="\n")) 
 
    cat("\\multicolumn{4}{l}{\\textbf{OBJETIVOS ESTRATÉGICOS}} \\\\\n") 
 
    areas = sort(programa[, unique(AREA_TEMATICA_DESC)]) 
    obj_estrategicos = lapply(areas, function(x){ 
      sort(programa[AREA_TEMATICA_DESC==x, unique(OBJETIVOS_ESTRATEGICOS)]) }) 
 
    names(obj_estrategicos) = areas 
 
    gera_areas_obj_estrategicos = function(nome, obj_estrategicos){ 
      inicio = paste0("& \\multicolumn{3}{l}{\\textbf{- ", nome, "}} \\\\") 
 
      if(length(obj_estrategicos[[nome]])>1 |  obj_estrategicos[[nome]][1]!=""){ 
 
        objetivos_estrategicos = paste(lapply(obj_estrategicos[[nome]], function(x){ 
          paste0("&  & \\multicolumn{2}{J{17cm}}{- ", x, "} \\\\") 
          }), collapse = "\n") 
      } else{ 
        objetivos_estrategicos  = "" 
      } 
 
      return(paste0(inicio, "\n", objetivos_estrategicos)) 
 
    } 
 
    cat(paste(lapply(names(obj_estrategicos), function(x) gera_areas_obj_estrategicos(x, obj_estrategicos)), 
              collapse = "\n")) 
 
    cat("\\multicolumn{4}{l}{\\textbf{DIRETRIZES ESTRATÉGICAS}} \\\\\n") 
     
    dir_estrategicas = sort(programa[, unique(DIRETRIZES_ESTRATEGICAS)]) 
    cat(paste0("&  & \\multicolumn{2}{J{17cm}}{- ", dir_estrategicas, "} \\\\")) 
 
    cat("\n\\end{longtable}\n") 
 
    # FIM TABELA 
