"""
Geração do PDF dos volumes a partir dos templates Jinja.
"""
import os
import jinja2
import subprocess
from pathlib import Path

from utils.python.funcoes import ANOS, PPAG

TINYTEX = Path('.venv/tinytex').resolve()


def renderiza(pasta, nome, **contexto):
    """Texto do .tex do volume, com o template preenchido pelos dados."""
    ambiente = jinja2.Environment(
        loader=jinja2.FileSystemLoader([pasta, 'utils/jinja2']),
        block_start_string=r'\BLOCK{',
        block_end_string='}',
        variable_start_string=r'\VAR{',
        variable_end_string='}',
        comment_start_string=r'\#{',
        comment_end_string='}',
        trim_blocks=True,
        lstrip_blocks=True,
        keep_trailing_newline=True,
        undefined=jinja2.StrictUndefined,
    )
    return ambiente.get_template(f'{nome}.tex.j2').render(anos=ANOS, ppag=PPAG, **contexto)


def compila(pasta, aux_files, nome):
    """Compila o .tex com o pdflatex do TinyTeX e move o pdf para `pdf/`."""
    for extensao in ('aux', 'toc', 'out'):
        (aux_files / f'{nome}.{extensao}').unlink(missing_ok=True)

    pdflatex = next(TINYTEX.glob('bin/*/pdflatex.exe' if os.name == 'nt' else 'bin/*/pdflatex'))
    ambiente = os.environ | {
        'PATH': os.pathsep.join([str(pdflatex.parent), os.environ['PATH']]),
        'TEXINPUTS': os.pathsep.join([str(pasta), 'utils/jinja2', 'utils', '']),
        'TEXMFVAR': str(TINYTEX / 'texmf-var'),
    }
    comando = [
        pdflatex,
        '-interaction=batchmode',
        f'-output-directory={aux_files}',
        aux_files / f'{nome}.tex',
    ]
    anteriores = []
    for _ in range(10):
        subprocess.run(comando, env=ambiente, check=True, stdout=subprocess.DEVNULL)
        auxiliares = [
            (aux_files / f'{nome}.{extensao}').read_bytes()
            for extensao in ('aux', 'toc', 'out')
            if (aux_files / f'{nome}.{extensao}').exists()
        ]
        if auxiliares == anteriores:
            break
        anteriores = auxiliares
    else:
        raise RuntimeError(f'{nome}.tex não estabilizou após 10 execuções do pdflatex')

    Path('pdf').mkdir(exist_ok=True)
    os.replace(aux_files / f'{nome}.pdf', f'pdf/{nome}.pdf')
