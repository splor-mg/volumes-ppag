ler_localizadores = function(caminho){
  source('config/helper_ler_bancos.R', encoding = 'utf-8')  
  # ======================================================================
  # Abre o arquivo bancos/localizadores_Todos_planejamento.txt. A função:
  # 1. Checa se o banco possui as variáveis esperadas
  # 2. Muda o nome das variáveis
  # 3. Checa se o tipo das variáveis é o esperado.
  # ======================================================================
  
  caminho = ultimo_banco_modificado(caminho)
  cat("     Utilizando ", caminho, "... \n")
  
  if(grepl(".+txt$", caminho)){
    
    localizadores = load_localizadores(caminho)
    names(localizadores) = removeAcentos(make.names(names(localizadores)))
    
  } else if(grepl(".+xlsx$", caminho)){
    
    localizadores = data.table(read_excel(caminho, sheet=1))
    names(localizadores) = removeAcentos(names(localizadores))
    names(localizadores) = removeEspacos(names(localizadores))
    
    localizadores = localizadores[!is.na(codigo.do.programa)]
  }
  
  varsValores = names(localizadores)[grepl("(.+)\\.(\\d{4})", names(localizadores))]
  
  nomes_esperados = c(
    "codigo.do.programa", 
    "codigo.da.area.tematica", 
    "area.tematica", 
    "exclusao.logica.do.programa",
    "codigo.da.acao", 
    "titulo.da.acao", 
    "codigo.da.unidade.orcamentaria.responsavel.pela.acao", 
    "exclusao.logica.da.acao",
    "exclusao.logica.do.localizador",
    "codigo.da.regiao.geografica.intermediaria",
    "regiao.geografica.intermediaria",
    varsValores
    )
  
  novos_nomes = c("PROGRAMA_COD", 
                  "AREA_TEMATICA_COD", 
                  "AREA_TEMATICA_DESC",
                  "EXC_LOGICA_PROG", 
                  "ACAO_COD", "ACAO_DESC", 
                  "UO_COD", "EXC_LOGICA_ACAO", 
                  "EXC_LOGICA_LOCALIZADOR", 
                  "REGIAO_COD", "REGIAO_DESC",
                  toupper(paste0("VL_", gsub("(.+)\\.(\\d{4})", "\\1_\\2", varsValores))))
  
  varEsperadas_naoIndentificadas = setdiff(nomes_esperados, names(localizadores))
  
  if(length(varEsperadas_naoIndentificadas) > 0){
    stop("Em ler_localizadores(): Variável(is) ", 
         paste(varEsperadas_naoIndentificadas, collapse=" "), "não encontrada(s) no banco")
  }
  
  setnames(localizadores, nomes_esperados, novos_nomes)
  
  localizadores = trata_exc_logica(localizadores)
  
  localizadores = localizadores[substr(toupper(EXC_LOGICA_PROG),1,1)=="F" & 
                                  substr(toupper(EXC_LOGICA_ACAO),1,1)=="F" & 
                                  substr(toupper(EXC_LOGICA_LOCALIZADOR),1,1)=="F",]
  
  localizadores = localizadores[, novos_nomes[!grepl("^EXC_LOGICA.+", novos_nomes)], with=F]
  
  localizadores[, PROGRAMA_COD := as.numeric(PROGRAMA_COD)]
  localizadores[, UO_COD := as.numeric(UO_COD)]
  
  verificaTipoVariaveis(
    localizadores, 
    c("AREA_TEMATICA_DESC",
      "ACAO_DESC", 
      "REGIAO_DESC", 
      "AREA_TEMATICA_COD", 
      "AREA_TEMATICA_DESC"))
  
  return(localizadores)
}
