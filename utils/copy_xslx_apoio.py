from pathlib import Path
import shutil

datapackages_dir = Path('datapackages/apoio/data-raw/')
bancos_dir = Path('bancos/')


items = [
 (datapackages_dir / 'ficha_tecnica.xlsx', bancos_dir / 'ficha_tecnica.xlsx'),
 ]

for item in items:
    print("Lendo arquivo", item[0])
    shutil.copy(item[0], item[1])
    print(f"Arquivo salvo em ", item[1])