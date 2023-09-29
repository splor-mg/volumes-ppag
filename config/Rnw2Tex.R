# =============================================================
# Gera arquivo .Rnw do volume final.
# Esse script não foi desenvolvido para rodar os Rnw de layouts
#
# Apresenta avisos no bash referente a presença de conteúdo em
# logs/log.Rout e logs/warningsV\d{1}.Rout
# =============================================================

args = commandArgs(trailingOnly=TRUE)
source("config/limpaDir.R")

# =====================================================
# Verifica se no arquivo de warnings tem algo
avisosRnw = readLines(paste0("logs/warningsV",args[2],".Rout"))
if(length(avisosRnw)>0){
  cat("!-- Codigo R em volume", args[1], ".Rnw apresenta warnings(). Verificar logs/warningsV",
      args[1],".Rout\n", sep = "")
}

avisosR = readLines(paste0("logs/log.Rout"))
if(length(avisosR)>0){
  cat("!-- Verificar logs/log.Rout ...\n")
}

cat("-- Iniciando volume", args[1], ".pdf ...\n", sep = "")

copia_capa = file.copy("Rnw/capaPPAG.pdf", ".")
copia_load_bbt = file.copy("Rnw/load_bibliotecas.tex", ".")
copia_introducao = file.copy("Rnw/introducao.pdf", ".")

gera_pdf = system(paste0("R CMD Sweave --encoding=utf-8 --pdf ./Rnw/", args[1] ,".volume", args[2],".Rnw"))

remove_load_bbt = file.remove("load_bibliotecas.tex")
remove_capa = file.remove("capaPPAG.pdf")
remove_introducao = file.remove("introducao.pdf")

limpaDir(origem = "./")
