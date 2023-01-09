# ===================================================
# Gera todas as dependências para gerar o volume 1

dependencias = c("data/programa_planejamento.csv",
                 "data/valor_programa_por_territorio.csv",
                 "data/valores_programa.csv", 
                 "data/sumario_v1.csv", 
                 "bancos/!PERMANENTE_ficha_tecnica.xlsx",
                 "Rnw/1.volume1.Rnw", 
                 "Rnw/PROGRAMAS.Rnw", 
                 "Rnw/PARTIC_TERRITORIO_PROGRAMA.Rnw",
                 "Rnw/capaPPAG.pdf")
  
arquivos = paste0(dependencias)
write(arquivos, file = stdout())
