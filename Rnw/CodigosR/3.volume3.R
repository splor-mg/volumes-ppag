  # INICIO TABELA 
   
  dir_ppag = gsub("(.+PPAG).*", "\\1", getwd()) 
  dir_latex = paste0(dir_ppag, "/Rnw") 
  dir_codigosR = paste0(dir_latex, "/CodigosR") 
   
  source(paste0(dir_codigosR, "/3_PROGRAMAS_COMPLETO.R"), encoding = "UTF-8") 
   
 
 
 
 
  source(paste0(dir_codigosR, "/FICHA_TECNICA.R"), encoding = "UTF-8") 
    
  # FIM TABELA 
