import os
import logging
import shutil
import subprocess
import tempfile
import pytinytex
import typer
from pathlib import Path

from utils.python.funcoes import log
from utils.python.latex import TINYTEX

PASTAS = ['data', 'volume1/pdf', 'volume2/pdf', 'pdf', 'logs', 'datapackages']

VERSAO_TINYTEX = '2026.03'
CTAN = 'https://www.texlive.info/tlnet-archive/2026/03/01/tlnet'
PACOTES = [
    'auxhook', 'bigintcalc', 'bitset', 'booktabs', 'colortbl', 'ec', 'epstopdf-pkg',
    'eso-pic', 'etoolbox', 'fancyhdr', 'float', 'gensymb', 'geometry', 'gettitlestring',
    'graphics', 'helvetic', 'hycolor', 'hyperref', 'iftex', 'infwarerr', 'intcalc',
    'koma-script', 'kvdefinekeys', 'kvoptions', 'kvsetkeys', 'ltxcmds', 'metafont', 'mfware',
    'multirow', 'pdfescape', 'pdflscape', 'pdfpages', 'pdftexcmds', 'psnfss', 'ragged2e',
    'refcount', 'rerunfilecheck', 'tocloft', 'tools', 'uniquecounter', 'url', 'xcolor',
]

app = typer.Typer()

logger = logging.getLogger(__spec__.name)


@app.callback()
def callback():
    """
    Utilitários do projeto.
    """


@app.command()
def reset():
    """Apaga data, datapackages, pdfs e logs gerados."""
    with log('reset'):
        limpas = []
        for pasta in PASTAS:
            itens = [item for item in Path(pasta).glob('*')]
            for item in itens:
                if item.is_dir():
                    shutil.rmtree(item)
                else:
                    item.unlink()
            if itens:
                limpas.append(pasta)
        logger.info(f'Pastas limpas: {", ".join(limpas)}' if limpas else 'Nada para limpar')


@app.command()
def latex():
    """
    Instala o LaTeX (TinyTeX) e os pacotes usados pelos volumes em `.venv/tinytex`.
    """
    shutil.rmtree(TINYTEX, ignore_errors=True)
    with tempfile.TemporaryDirectory() as download:
        pytinytex.download_tinytex(
            version=VERSAO_TINYTEX,
            variation=1,
            target_folder=TINYTEX,
            download_folder=download,
        )
    tlmgr = next(TINYTEX.glob('bin/*/tlmgr.bat' if os.name == 'nt' else 'bin/*/tlmgr'))
    subprocess.run([tlmgr, 'option', 'repository', CTAN], check=True)
    subprocess.run([tlmgr, 'install', *PACOTES], check=True)


if __name__ == '__main__':
    app()
