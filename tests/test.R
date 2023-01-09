config <- yaml::yaml.load_file("config/config.yaml")

if(config$test$run_tests == TRUE) {
  resultado_testes <- list() # store tests results
  #====================================================================
  # run helpers
  helper_files <- list.files("tests/test/", pattern = "^helper_")
  helper_paths <- paste0("tests/test/", helper_files)
  invisible(Map(source, helper_paths, encoding = "utf-8"))
  
  #====================================================================
  # run tests
  stem <- names(config$test$tests)[as.logical(config$test$tests)]
  stem <- c(config$test$base, stem)
  files <- paste0("tests/test/test_", stem, ".R")
  invisible(Map(source, files, encoding = "utf-8"))
  
  #====================================================================
  # results
  output <- data.table::rbindlist(resultado_testes, fill = TRUE)
  
} else {
  #====================================================================
  # results
  output <- data.frame(CONTEXTO = "Os testes est?o configurados para n?o serem executados")
}
  
#====================================================================
# export results
relatorios::exporta_csv(output, file = "data/testes.csv", row.names = F, na = "")
