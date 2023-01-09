test_greater_than <- function(x, y,
                              descricao = "",
                              contexto = "",
                              label_x = "Receita", label_y = "Despesa"
                              ) {
  
  # Calcula resultado do teste
  diff <- round(x - y, 2)
  resultado <- ifelse(diff >= 0, TRUE, FALSE)
  
  # Formata valores
  pretty_x <- format(x, big.mark = ".", decimal.mark = ",", nsmall = 2,
                      scientific = FALSE)
  pretty_y <- format(y, big.mark = ".", decimal.mark = ",", nsmall = 2,
                      scientific = FALSE)
 
  pretty_diff <- format(abs(diff), big.mark = ".", decimal.mark = ",", nsmall = 2,
                        scientific = FALSE)
  
  # Cria mensagem em caso teste negativo
  msg <- ifelse(diff < 0, 
                     paste(label_y, "maior que", label_x, "em R$", pretty_diff), "ok")
  # ---                     
  
  # Output
  output <- data.frame(CONTEXTO = contexto,
                       DESC = descricao,
                       RESULTADO = resultado,
                       DIFF_MSG = msg,
                       VALOR_X = pretty_x,
                       VALOR_Y = pretty_y)

  n <- length(resultado_testes)
  resultado_testes[[n+1]] <<- output

}
