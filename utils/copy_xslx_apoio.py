from pathlib import Path
import shutil

ppo_dir =Path('datapackages/ppo/data/')
apoio_dir = Path('datapackages/apoio/data-raw/')
bancos_dir = Path('bancos/')

items = [
 (apoio_dir / 'ficha_tecnica.xlsx', bancos_dir / 'ficha_tecnica.xlsx'),
 (ppo_dir / 'BASE_QDD_FISCAL.xlsx', bancos_dir / 'BASE_QDD_FISCAL.xlsx'),
 (ppo_dir / 'BASE_QDD_INVESTIMENTO.xlsx', bancos_dir / 'BASE_QDD_INVESTIMENTO.xlsx'),
 (ppo_dir / 'acoes_planejamento.txt', bancos_dir / 'acoes_planejamento.txt'),
 (ppo_dir / 'indicadores_planejamento.txt', bancos_dir / 'indicadores_planejamento.txt'),
 (ppo_dir / 'localizadores_todos_planejamento.txt', bancos_dir / 'localizadores_todos_planejamento.txt'),
 (ppo_dir / 'programas_planejamento.txt', bancos_dir / 'programas_planejamento.txt'),
 ]

for item in items:
    print("Lendo arquivo", item[0])
    shutil.copy(item[0], item[1])
    print("Arquivo salvo em", item[1])
