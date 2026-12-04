"""
Gera pdf/volume1.pdf a partir dos templates Jinja em volume1/jinja2.
"""
import logging
from pathlib import Path

from utils.python.funcoes import le_tabela, log
from utils.python.latex import compila, renderiza
from utils.python.volumes import prepara_anexo1

NOME = 'volume1'
DADOS = Path('data')
JINJA2 = Path('volume1/jinja2')
AUX_FILES = Path('volume1/pdf/aux_files')

logger = logging.getLogger(__spec__.name)

with log(NOME):
    logger.info('Iniciando pdf/volume1.pdf')
    tex = renderiza(
        JINJA2,
        NOME,
        programas=prepara_anexo1(),
        ficha_tecnica=le_tabela(DADOS / 'ficha_tecnica.txt').to_dict('records'),
    )
    AUX_FILES.mkdir(parents=True, exist_ok=True)
    (AUX_FILES / f'{NOME}.tex').write_text(tex, encoding='utf-8')
    compila(JINJA2, AUX_FILES, NOME)
