# ===============================
# Script inicial para o Makefile

dir_ppag = gsub("(.+PPAG).*", "\\1", getwd())
dir_latex = paste0(dir_ppag, "/Rnw")
dir_codigosR = paste0(dir_latex, "/CodigosR")

# Recortes dos arquivos Rnw para obter os códigos em R
source(paste0(dir_ppag, "/config/funcoes.R"), encoding = "UTF-8")

getCodigoR(paste0(dir_latex, "/1.volume1.Rnw"), dir_codigosR)
getCodigoR(paste0(dir_latex, "/2.volume_geral.Rnw"), dir_codigosR)
getCodigoR(paste0(dir_latex, "/2.volume_estrat.Rnw"), dir_codigosR)
getCodigoR(paste0(dir_latex, "/3.volume3.Rnw"), dir_codigosR)


diretorio = dir(paste0(dir_ppag, "/logs/"))

for(arquivo in diretorio[!grepl("(.+_\\d{4}.+)", diretorio)]){
  if(file.size(paste0("logs/", arquivo))>0){

    prefixo = gsub("(.+)\\.Rout", "\\1", arquivo)

    bckp_logs = file.copy(from = paste0("logs/", arquivo),
                          to = paste0("logs/", prefixo, "_", format(Sys.time(), "%Y-%m-%d-h%Hm%M"),".Rout"))

    if(!file.remove(paste0(dir_ppag, "/logs/", arquivo))) warning("Arquivo ", arquivo, " em logs/ não excluído!")
  }
}
