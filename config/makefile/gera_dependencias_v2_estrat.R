# ===================================================
# Gera todas as dependências para gerar o volume 2

dependencias = c("Rnw/PROGRAMAS.Rnw",
                 "Rnw/INDICADORES.Rnw",
                 "Rnw/VALOR_PROGRAMAS.Rnw",
                 "Rnw/ACAO_DESC.Rnw",
                 "Rnw/ACAO_TERRITORIOS.Rnw",
                 "Rnw/2_CONTRA_CAPA_SETOR_UO.Rnw",
                 "Rnw/FICHA_TECNICA.Rnw",
                 "Rnw/2_PROGRAMAS_ACOES_SETOR_GOV.Rnw",
                 "Rnw/2_PROGRAMAS_INCL_EXCL_ACOES.Rnw",
                 "Rnw/2_ACOES_INCL_EXCL_COMPLETO.Rnw",
                 "Rnw/PROGRAMAS_INCL_EXCL_LAYOUT.Rnw",
                 "Rnw/ACOES_INCL_EXCL_LAYOUT.Rnw",
                 "Rnw/2.volume_estrat.Rnw",
                 "data/programas_incluidos_excluidos.csv",
                 "data/acoes_incluidas_excluidas.csv",
                 "config/suporte/anos.txt",
                 "config/suporte/ppag.txt",
                 "data/sumario_v2.csv",
                 "data/programa_planejamento.csv",
                 "data/indicadores_planejamento.csv",
                 "data/valores_programa.csv",
                 "data/acoes_planejamento.csv",
                 "data/acao_territorios.csv",
                 "Rnw/2.volume_estrat.Rnw",
                 "Rnw/capaPPAG.pdf")

arquivos = paste0(dependencias)
write(arquivos, file = stdout())
