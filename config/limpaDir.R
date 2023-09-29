
limpaDir = function(origem = "./Rnw/"){
  
  # =====================================================================================
  # Limpa o diretorio Rnw do projeto.
  # Arquivos .pdf que não sejam o volume vão para pdf/layouts. Os volumes vão para pdf/
  # Os demais arquivos auxiliares do latex vão para pdf/aux_files. Destes, apenas 
  # .tex e .logs são mantidos no git
  # =====================================================================================
  
  Rnw_dir = dir(origem)
  arquivo_volume_pdf = Rnw_dir[grepl("^\\d{1}\\..+\\.pdf", Rnw_dir)]
  arquivos_layout_pdf = Rnw_dir[grepl("^(?!\\d{1}\\.).+\\.pdf", Rnw_dir, perl = T)]
  arquivos_layout_pdf = arquivos_layout_pdf[!grepl("^(capa|graficos|introducao).*", arquivos_layout_pdf)]
  
  recorta_layouts = lapply(arquivos_layout_pdf, function(x) recortarFile(paste0(origem, x), "pdf/layouts/"))
  recorta_volumes = lapply(arquivo_volume_pdf, function(x) recortarFile(paste0(origem, x), "pdf/"))
  
  arquivos_aux = Rnw_dir[grepl(".+\\.(log|gz|tex|aux|out|toc|sty)", Rnw_dir)]
  arquivos_aux = arquivos_aux[!grepl("load_bibliotecas", arquivos_aux)]
  
  recorta_aux = lapply(arquivos_aux, function(x) recortarFile(paste0(origem, x), "pdf/aux_files/"))
}


recortarFile = function(origem, destino){
  
  # =============================================
  # Utiliza a função copiar a remover arquiivos 
  # para criar uma função de recorte
  # =============================================
  
  if(file.copy(from = origem, to = destino, overwrite = T)){
    if(file.remove(origem)==F){
      stop("Erro ao remover ", gsub(".+/(.+\\..+)", "\\1", origem))
    }
  } else{
    stop("Erro ao copiar ", gsub(".+/(.+\\..+)", "\\1", origem))
  }
}


limpaDir()

