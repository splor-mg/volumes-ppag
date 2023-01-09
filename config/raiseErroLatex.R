raiseErroLatex = function(arquivo_log){
  
  logs = readLines(arquivo_log, warn = F)
  
  indices_erro = which(grepl("^!.+", logs))
  indices_final = indices_erro + 10

  indices_final[indices_final>=length(logs)] = length(logs)

  return(stop(paste0(logs[indices_erro:indices_final], collapse = "\n")))
}
