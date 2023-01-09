ler_acoes_planejamento = function(caminho){
  source('config/helper_ler_bancos.R', encoding = 'utf-8')
  # ===============================================================
  # Abre o arquivo bancos/acoes_planejamento.txt. A função:
  # 1. Checa se o banco possui as variáveis esperadas
  # 2. Muda o nome das variáveis
  # 3. Checa se o tipo das variáveis é o esperado.
  # ===============================================================

  caminho = ultimo_banco_modificado(caminho)
  cat("     Utilizando ", caminho, "... \n")

  if(grepl(".+txt$", caminho)){
    acoes_planejamento = load_acoes(caminho)
    names(acoes_planejamento) = removeAcentos(make.names(names(acoes_planejamento)))
  } else if(grepl(".+xlsx$", caminho)){

    acoes_planejamento = data.table(read_excel(caminho, sheet=1))
    names(acoes_planejamento) = removeAcentos(names(acoes_planejamento))
    names(acoes_planejamento) = removeEspacos(names(acoes_planejamento))

    acoes_planejamento = acoes_planejamento[!is.na(codigo.do.programa)]
    setnames(acoes_planejamento, "publico-alvo", "publico.alvo")

  }

  varsValores = names(acoes_planejamento)[grepl("previsao.+(\\d{4})", names(acoes_planejamento))]

  nomes_esperados = c("codigo.do.programa", 
                      "nome.do.programa",
                      "exclusao.logica.do.programa",
                      "codigo.da.area.tematica", 
                      "area.tematica",
                      "codigo.da.unidade.orcamentaria.responsavel.pela.acao",
                      "unidade.orcamentaria.responsavel.pela.acao",
                      "codigo.da.funcao",
                      "codigo.da.acao", 
                      "titulo.da.acao",
                      "codigo.do.identificador.de.acao.governamental..iag.",
                      "identificador.de.acao.governamental..iag.",
                      #"tema.estrategico",
                      "projeto.estrategico",
                      "exclusao.logica.da.acao",
                      "finalidade.da.acao",
                      "produto",
                      "unidade.de.medida.do.produto",
                      "publico.alvo", 
                      "setor.de.governo",
                      varsValores)

  novos_nomes = c("PROGRAMA_COD", 
                  "PROGRAMA_DESC",
                  "EXC_LOG_PROGRAMA",
                  "AREA_TEMATICA_COD", 
                  "AREA_TEMATICA_DESC",
                  "UO_COD",
                  "UO_DESC",
                  "FUNCAO_COD",
                  "ACAO_COD",
                  "ACAO_DESC",
                  "IAG_COD", 
                  "IAG_DESC",
                  #"TEMA_ESTRATEGICO", 
                  "PROJETO_ESTRATEGICO",
                  "EXC_LOG_ACAO",
                  "ACAO_FINALIDADE",
                  "PRODUTO",
                  "UNID_MEDIDA_PRODUTO",
                  "PUBLICO_ALVO", 
                  "SETOR_DE_GOVERNO",
                  toupper(paste0("VL_", gsub("previsao\\.(.+)a\\.(\\d{4})", "\\1o_\\2", varsValores))))

  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(acoes_planejamento))

  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_acoes_planejamento(): Variável(is) ",
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }

  setnames(acoes_planejamento, nomes_esperados, novos_nomes)

  acoes_planejamento = trata_exc_logica(acoes_planejamento)

  acoes_planejamento = acoes_planejamento[substr(toupper(EXC_LOG_PROGRAMA),1,1)=="F" &
                                            substr(toupper(EXC_LOG_ACAO),1,1)=="F", ]

  acoes_planejamento = acoes_planejamento[, novos_nomes[!grepl("^EXC_LOG", novos_nomes)], with=F]

  acoes_planejamento[, PROGRAMA_COD := as.numeric(PROGRAMA_COD)]
  acoes_planejamento[, UO_COD := as.numeric(UO_COD)]

  verificaTipoVariaveis(acoes_planejamento, c("PROGRAMA_DESC",
                                              "UO_DESC", 
                                              "ACAO_DESC", 
                                              "IAG_DESC",
                                              "AREA_TEMATICA_COD", 
                                              "AREA_TEMATICA_DESC",
                                              #"TEMA_ESTRATEGICO",
                                              "PROJETO_ESTRATEGICO",
                                              "ACAO_FINALIDADE", 
                                              "PRODUTO",
                                              "UNID_MEDIDA_PRODUTO",
                                              "PUBLICO_ALVO",
                                              "SETOR_DE_GOVERNO"))

  return(acoes_planejamento)
}
