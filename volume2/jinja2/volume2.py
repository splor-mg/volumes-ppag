"""
Gera pdf/volume2.pdf a partir dos templates Jinja em volume2/jinja2.
"""
import logging
from pathlib import Path

from utils.python.funcoes import le_tabela, log
from utils.python.latex import compila, renderiza
from utils.python.volumes import prepara_anexo3, prepara_anexo2

NOME = 'volume2'
DADOS = Path('data')
JINJA2 = Path('volume2/jinja2')
AUX_FILES = Path('volume2/pdf/aux_files')

logger = logging.getLogger(__spec__.name)

with log(NOME):
    logger.info('Iniciando pdf/volume2.pdf')
    incluidos, excluidos, acoes_programas = prepara_anexo3()
    tex = renderiza(
        JINJA2,
        NOME,
        uos=prepara_anexo2(),
        incluidos=incluidos,
        excluidos=excluidos,
        acoes_programas=acoes_programas,
        ficha_tecnica=le_tabela(DADOS / 'ficha_tecnica.txt').to_dict('records'),
    )
    AUX_FILES.mkdir(parents=True, exist_ok=True)
    (AUX_FILES / f'{NOME}.tex').write_text(tex, encoding='utf-8')
    compila(JINJA2, AUX_FILES, NOME)
