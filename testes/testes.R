test_qdd_programa_planejamento = function(qdd_total, caminho_programa_plan){
  
  #==================================================================================
  # Compara os valores totais por programa para os anos 2017, 2018, 2019 e 2020
  # entre os bancos qdd_total (junção entre BASE_QDD, BASE_QDD_PLURIANUAL, 
  # BASE_QDD_PLURIANUAL_INVEST, BASE_QDD_INVESTIMENTO) e programa_planejamento.txt
  #==================================================================================
  
  programa_planejamento = ler_programa_planejamento(caminho_programa_plan)
  vars_vl_programa = which(grepl("^VL.+", names(programa_planejamento)))
  
  programa_planejamento = programa_planejamento[, lapply(.SD, mean), by=c("PROGRAMA_COD"), 
                                                .SDcols = vars_vl_programa]
  
  vars_vl_qdd_total = which(grepl("^VL.+", names(qdd_total)))
  anos = as.numeric(gsub("VL_QDD_(\\d{4})", "\\1",  names(qdd_total)[vars_vl_qdd_total]))
  
  
  qdd_total = qdd_total[,lapply(.SD, function(x) sum(x, na.rm=T)), by=c("PROGRAMA_COD"), 
                        .SDcols = vars_vl_qdd_total]
  
  teste = mergeDT(qdd_total, programa_planejamento, by="PROGRAMA_COD", all=T)
  teste[is.na(teste)] = 0
  
  for(ano in anos){
    teste[, paste0("DIFF_QDD-PROG_", ano):=get(paste0("VL_QDD_", ano)) - get(paste0("VL_PROG_TOTAL_", ano))]
  }
  
  is_apenasZero = teste[, unlist(lapply(.SD, unique), use.names = F), 
                        .SDcols = which(grepl("^DIFF.+", names(teste)))]
  
  teste[, DIFF:=apply(.SD, 1, sum), .SDcols = which(grepl("^DIFF.+", names(teste)))]
  
  if(TRUE %in% (is_apenasZero>1)){
    
    warning("Os valores nos QDD(s), por programa, são diferentes dos apresentados em programa_planejamento\n",
            "Diferenças salvas em logs/testeV3_QDD_programas_planejamentos.csv")
    write.csv2(teste[abs(round(DIFF,1))>1, ], "logs/teste_V3_QDD_programas_planejamentos.csv", row.names=F)
  }
}


test_acoes_localizadores = function(caminho, localizadores_planejamento){
  
  #==================================================================================
  # Compara os valores totais por AÇÃO e UO para os anos 2017, 2018, 2019 e 2020
  # entre os bancos acoes_planejamento.txt e localizadores_planejamento.txt
  #==================================================================================

  acoes = ler_acoes_planejamento(caminho)

  ind_vars_VL = which(grepl("VL_(.+)_(\\d{4})", names(localizadores_planejamento)))
  vars_VL = names(localizadores_planejamento)[ind_vars_VL]
  anos = unique(as.numeric(gsub("VL_(.+)_(\\d{4})", "\\2", vars_VL)))

  localizadores = copy(localizadores_planejamento)
  
  localizadores = localizadores[, lapply(.SD, function(x) sum(x, na.rm=T)),
                                  by=list(ACAO_COD, UO_COD), 
                                  .SDcols = ind_vars_VL]

  setnames(localizadores, vars_VL, gsub("VL_(.+)_(\\d{4})", "LOC_\\1_\\2", vars_VL))

  acoes = acoes[, c("ACAO_COD", "UO_COD", names(acoes)[grepl("^VL.+", names(acoes))]), with=F]

  teste = mergeDT(acoes, localizadores, by=c("ACAO_COD", "UO_COD"), all=T)
  teste[is.na(teste)] = 0

  for(ano in anos){
    teste[, paste0("DIFF_L-A_FINANCEIRO_", ano):=get(paste0("LOC_FINANCEIRO_", ano)) - get(paste0("VL_FINANCEIRO_", ano))]
    teste[, paste0("DIFF_L-A_FISICO_", ano):=get(paste0("LOC_FISICO_", ano)) - get(paste0("VL_FISICO_", ano))]
  }

  is_apenasZero = teste[, unlist(lapply(.SD, unique), use.names = F), 
                        .SDcols = which(grepl("^DIFF.+", names(teste)))]

  teste[, DIFF:=apply(.SD, 1, sum), .SDcols = which(grepl("^DIFF.+", names(teste)))]

  if(TRUE %in% (is_apenasZero>1)){
    
    warning("Os valores em acoes_planejamento.txt por ACAO e UO, são diferentes dos apresentados em ",
            "localizadores_planejamento.txt \n Diferenças salvas em logs/testeV3_ACAO_LOCALIZADORES.csv")
    write.csv2(teste[abs(round(DIFF,1))>1, ], "logs/testeV3_ACAO_LOCALIZADORES.csv", row.names=F)
  }
}
