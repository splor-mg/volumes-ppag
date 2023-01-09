ler_acoes_incluidas_excluidas = function(caminho){
  source('config/helper_ler_bancos.R', encoding = 'utf-8')
  # ===============================================================
  # Abre o arquivo bancos/acoes_planejamento.txt para o volume 2
  # de Ações incluídas e excluídas
  # ===============================================================
  
  caminho = ultimo_banco_modificado(caminho)
  cat("     Utilizando ", caminho, "... \n")
  
  if(grepl(".+txt$", caminho)){
    
    acoes_planejamento = load_acoes(caminho)
    names(acoes_planejamento) = removeAcentos(make.names(names(acoes_planejamento)))
    
  }else if(grepl(".+xlsx$", caminho)){
    
    acoes_planejamento = data.table(read_excel(caminho, sheet=1))
    names(acoes_planejamento) = removeAcentos(names(acoes_planejamento))
    names(acoes_planejamento) = removeEspacos(names(acoes_planejamento))
    
    acoes_planejamento = acoes_planejamento[!is.na(codigo.do.programa)]
    acoes_planejamento = trata_exc_logica(acoes_planejamento)
  }
  
  nomes_esperados = c("codigo.do.programa", 
                      "exclusao.logica.do.programa", "programa.novo",
                      "codigo.da.acao", "titulo.da.acao", "exclusao.logica.da.acao", 
                      "codigo.da.unidade.orcamentaria.responsavel.pela.acao", "nova.acao",
                      "unidade.orcamentaria.responsavel.pela.acao", 
                      "justificativa.de.inclusao.ou.exclusao.da.acao",
                      "finalidade.da.acao")
  
  novos_nomes = c("PROGRAMA_COD", "IS_EXC_LOG_PROGRAMA",  "IS_PROGRAMAS_NOVOS",
                  "ACAO_COD", "ACAO_DESC", "IS_EXC_LOG_ACAO", 
                  "UO_COD", "IS_NOVA_ACAO",
                  "UO_DESC", "JUSTIFICATIVA",
                  "FINALIDADE")
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(acoes_planejamento))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_acoes_planejamento(): Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }
  
  setnames(acoes_planejamento, nomes_esperados, novos_nomes)
  
  acoes_planejamento = acoes_planejamento[, novos_nomes, with=F]
  
  acoes_planejamento = trata_exc_logica(acoes_planejamento, prefixo="IS")
  
  acoes_planejamento[, PROGRAMA_COD := as.numeric(PROGRAMA_COD)]
  acoes_planejamento[, UO_COD := as.numeric(UO_COD)]
  
  verificaTipoVariaveis(acoes_planejamento, c("IS_EXC_LOG_PROGRAMA", "IS_PROGRAMAS_NOVOS",
                                              "IS_EXC_LOG_ACAO", "UO_DESC", "JUSTIFICATIVA",
                                              "FINALIDADE","ACAO_DESC", "IS_NOVA_ACAO"))
  
  return(acoes_planejamento[!duplicated(acoes_planejamento),])
}
