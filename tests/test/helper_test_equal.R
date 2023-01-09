test_equal <- function(x, y, 
                       adj_x = 0, adj_y = 0,
                       descricao = "",
                       contexto = "",
                       desc_adj = "",
                       label_x = "Receita", label_y = "Despesa"
                       ) {
  
  # Calcula resultado do teste
  diff <- round(x + adj_x, 2) - round(y + adj_y, 2)
  resultado <- ifelse(diff == 0, TRUE, FALSE)
  
  # Formata valores
  pretty_x <- format(x, big.mark = ".", decimal.mark = ",", nsmall = 2)
  pretty_y <- format(y, big.mark = ".", decimal.mark = ",", nsmall = 2)
  
  pretty_adj_x <- format(adj_x, big.mark = ".", decimal.mark = ",", nsmall = 2)
  pretty_adj_y <- format(adj_y, big.mark = ".", decimal.mark = ",", nsmall = 2)
  
  pretty_diff <- format(abs(diff), big.mark = ".", decimal.mark = ",", nsmall = 2)
  
  # Cria mensagem em caso teste negativo
  msg <- ifelse(diff > 0, 
                     paste(label_x, "maior que", label_y , "em", pretty_diff),
                     ifelse(diff < 0,
                            paste(label_x, "menor que", label_y , "em", pretty_diff), "ok"))
  # ---                     
  
  # Output
  output <- data.frame(CONTEXTO = contexto,
                       DESC = descricao,
                       RESULTADO = resultado,
                       DIFF_MSG = msg,
                       VALOR_X = pretty_x,
                       VALOR_Y = pretty_y,
                       AJUSTE_X = pretty_adj_x, 
                       AJUSTE_Y = pretty_adj_y,
                       DESC_AJUSTE = desc_adj)
  
  n <- length(resultado_testes)
  resultado_testes[[n+1]] <<- output
  
}
