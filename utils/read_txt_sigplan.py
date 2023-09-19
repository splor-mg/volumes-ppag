from pathlib import Path

filenames = [
    Path('datapackages/sigplan/data-raw/acoes_planejamento.txt'),
    Path('datapackages/sigplan/data-raw/indicadores_planejamento.txt'),
    Path('datapackages/sigplan/data-raw/localizadores_todos_planejamento.txt'),
    Path('datapackages/sigplan/data-raw/programas_planejamento.txt'),
]


for filename in filenames:
    with open(filename, 'r', encoding='latin1') as source:
        print("Lendo arquivo", filename)
        content = source.read()

    output_path = Path('bancos') / filename.name
    with open(output_path, 'w', encoding='utf-8') as destination:
        destination.write(content)
        print(f"Arquivo salvo em {output_path}")
