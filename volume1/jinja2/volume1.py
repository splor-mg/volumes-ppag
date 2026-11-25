"""
Gera pdf/volume1.pdf a partir dos templates Jinja em volume1/jinja2.
"""
from pathlib import Path

from utils.python.funcoes import le_tabela
from utils.python.latex import compila, renderiza
from utils.python.volumes import prepara_volume1

NOME = 'volume1'
DADOS = Path('data')
JINJA2 = Path('volume1/jinja2')
AUX_FILES = Path('volume1/pdf/aux_files')

print('-- Iniciando pdf/volume1.pdf ...')
try:
    tex = renderiza(
        JINJA2,
        NOME,
        programas=prepara_volume1(),
        ficha_tecnica=le_tabela(DADOS / 'ficha_tecnica.txt').to_dict('records'),
    )
    AUX_FILES.mkdir(parents=True, exist_ok=True)
    (AUX_FILES / f'{NOME}.tex').write_text(tex, encoding='utf-8')
    compila(JINJA2, AUX_FILES, NOME)
except Exception:
    print('!- Verificar logs/volume1.log ...')
    raise
