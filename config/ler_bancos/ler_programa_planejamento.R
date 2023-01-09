ler_programa_planejamento = function(caminho){
  source('config/helper_ler_bancos.R', encoding = 'utf-8')
  # ===============================================================
  # Abre o arquivo bancos/programa_planejamento.txt. A função:
  # 1. Checa se o banco possui as variáveis esperadas
  # 2. Muda o nome das variáveis
  # 3. Checa se o tipo das variáveis é o esperado.
  # ===============================================================

  caminho = ultimo_banco_modificado(caminho)
  cat("     Utilizando ", caminho, "... \n")

  if(grepl(".+txt$", caminho)){

    programa_planejamento = load_programas(caminho)
    names(programa_planejamento) = removeAcentos(make.names(names(programa_planejamento)))

  } else if(grepl(".+xlsx$", caminho)){

    programa_planejamento = data.table(read_excel(caminho, sheet=1))
    names(programa_planejamento) = removeAcentos(names(programa_planejamento))
    names(programa_planejamento) = removeEspacos(names(programa_planejamento))

    ind_obj_sustentavel = max(which(grepl("sustentavel", names(programa_planejamento))))
    names(programa_planejamento)[ind_obj_sustentavel] = paste0(names(programa_planejamento)[ind_obj_sustentavel], ".1")
  }

  varsValores = names(programa_planejamento)[grepl("previsao.orcamentaria.+(\\d{4})", names(programa_planejamento), ignore.case = T)]

  nomes_esperados = c("codigo.do.programa", "nome.do.programa",
                      "exclusao.logica.do.programa",
                      "codigo.da.area.tematica", "area.tematica",
                      "objetivo.estrategico", "diretriz.estrategica",
                      "codigo.da.unidade.orcamentaria.responsavel.pelo.programa",
                      "unidade.orcamentaria.responsavel.pelo.programa",
                      "objetivo", "justificativa",
                      "titulo.do.objetivo.de.desenvolvimento.sustentavel",
                      "subtitulo.do.objetivo.de.desenvolvimento.sustentavel", varsValores)

  novos_nomes = c("PROGRAMA_COD", "PROGRAMA_DESC",
                  "EXC_LOGICA",
                  "AREA_TEMATICA_COD", "AREA_TEMATICA_DESC",
                  "OBJETIVOS_ESTRATEGICOS", "DIRETRIZES_ESTRATEGICAS",
                  "UO_COD",
                  "UO_DESC",
                  "OBJETIVO", "JUSTIFICATIVA",
                  "OBJ_DESENV_SUSTENTAVEL",
                  "OBJ_DESENV_SUSTENTAVEL_DESC",
                  paste0("VL_PROG_TOTAL_", gsub(".+(\\d{4})", "\\1", varsValores, ignore.case = T)))

  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(programa_planejamento))

  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_programa_planejamento(): Variável(is) ",
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }

  setnames(programa_planejamento, nomes_esperados, novos_nomes)

  programa_planejamento = trata_exc_logica(programa_planejamento)

  programa_planejamento = programa_planejamento[toupper(substr(EXC_LOGICA,1,1))=="F", ]

  programa_planejamento = programa_planejamento[, novos_nomes[!grepl("^EXC_LOGICA", novos_nomes)], with=F]

  programa_planejamento[, PROGRAMA_COD := as.numeric(PROGRAMA_COD)]

  verificaTipoVariaveis(programa_planejamento,
                        c("PROGRAMA_DESC", "EXCLUSAO_LOGICA",
                          "AREA_TEMATICA_COD", "AREA_TEMATICA_DESC",
                          "OBJETIVOS_ESTRATEGICOS", "DIRETRIZES_ESTRATEGICAS",
                          "UO_DESC", "OBJETIVO", "JUSTIFICATIVA",
                          "OBJ_DESENV_SUSTENTAVEL", "OBJ_DESENV_SUSTENTAVEL_DESC"))

  return(programa_planejamento)
}
