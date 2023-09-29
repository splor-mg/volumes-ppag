# ===================================================
# Gera todas as dependências para gerar o volume 3

dependencias = c("data/acao_territorios.csv", 
                 "data/acoes_planejamento.csv", 
                 "data/indicadores_planejamento.csv", 
                 "data/programa_planejamento.csv", 
                 "data/sumario_v3.csv", 
                 "data/valores_programa.csv",
                 "bancos/!PERMANENTE_ficha_tecnica.xlsx",
                 "Rnw/ACAO_DESC.Rnw", 
                 "Rnw/ACAO_TERRITORIOS.Rnw", 
                 "Rnw/INDICADORES.Rnw",
                 "Rnw/load_bibliotecas.tex", 
                 "Rnw/PROGRAMAS.Rnw", 
                 "Rnw/3_PROGRAMAS_COMPLETO.Rnw", 
                 "Rnw/VALOR_PROGRAMAS.Rnw",
                 "Rnw/3.volume3.Rnw",
                 "Rnw/capaPPAG.pdf",
                 "Rnw/introducao.pdf")

arquivos = paste0(dependencias)
write(arquivos, file = stdout())
