args = commandArgs(trailingOnly=TRUE)

del_arquivos = function(arquivo, caminho){
  # Deleta arquivos
  
  if(!file.remove(paste(caminho, arquivo, sep="/"))){
    warning(paste0("Arquivo ", caminho, "/", arquivo, " não deletado!"))
    
  }
}

removeArquivos = function(diretorio){
  # Remove todos os arquivos processados de determinado diretorio
  
  pasta = dir(diretorio)
  
  arquivos = pasta[grepl(".+\\.(csv|Rout)$", pasta)]
  if(length(arquivos)>0) del = lapply(arquivos, function(x) del_arquivos(x, diretorio))
}
  
if(args[1] %in% c("data", "logs")){
  removeArquivos(args[1])
} else{
  cat("Diretório não identificado. Espera-se argumento 'data' ou 'logs'\n")
}
