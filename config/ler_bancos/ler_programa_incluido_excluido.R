ler_programa_incluido_excluido = function(caminho){
  source('config/helper_ler_bancos.R', encoding = 'utf-8')
  # ===============================================================
  # Abre o arquivo bancos/programa_planejamento.txt para o
  # o volume 2 programas incluídos e excluídos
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

  }

  nomes_esperados = c("codigo.do.programa", "nome.do.programa",
                      "exclusao.logica.do.programa",
                      "programa.novo",
                      "justificativa.de.inclusao.ou.exclusao.do.programa",
                      "objetivo",
                      "codigo.do.orgao.responsavel.pelo.programa",
                      "orgao.responsavel.pelo.programa",
                      "codigo.da.unidade.orcamentaria.responsavel.pelo.programa")

  novos_nomes = c("PROGRAMA_COD", "PROGRAMA_DESC",
                  "IS_EXC_LOGICA",
                  "IS_PROGRAMA_NOVO",
                  "JUSTIF_INC_EXC",
                  "OBJETIVO",
                  "ORGAO_COD",
                  "ORGAO_DESC",
                  "UO_COD")


  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(programa_planejamento))

  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_programa_incluido_excluido(): Variável(is) ",
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }

  setnames(programa_planejamento, nomes_esperados, novos_nomes)

  programa_planejamento = programa_planejamento[, novos_nomes, with=F]

  programa_planejamento = trata_exc_logica(programa_planejamento, prefixo="IS")

  programa_planejamento[, PROGRAMA_COD := as.numeric(PROGRAMA_COD)]
  programa_planejamento[, ORGAO_COD := as.numeric(ORGAO_COD)]

  verificaTipoVariaveis(programa_planejamento, c("PROGRAMA_DESC", "IS_EXC_LOGICA", "IS_PROGRAMA_NOVO",
                                                 "JUSTIF_INC_EXC", "OBJETIVO", "ORGAO_DESC"))

  return(programa_planejamento[!duplicated(programa_planejamento), ])
}
