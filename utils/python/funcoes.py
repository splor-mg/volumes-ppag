"""
Funções auxiliares comuns aos volumes.
"""
import sys
import logging
import unicodedata
import pandas as pd
from contextlib import contextmanager
from pathlib import Path

ANOS = Path('utils/anos.txt').read_text().split()
PPAG = Path('utils/ppag.txt').read_text().strip()

logger = logging.getLogger(__name__)

CARACTERES_ESPECIAIS = str.maketrans({
    '\\': r'\textbackslash ',
    '$': r'\$',
    '#': r'\#',
    '%': r'\%',
    '&': r'\&',
    '_': r'\_',
    '{': r'\{',
    '}': r'\}',
    '^': '',
    'º': r'\degree',
    'ª': '$^a$',
    '~': '',
    '\x93': '"',
    '\x94': '"',
    '\x96': '-',
    '\x95': '-',
})


def corrige_caracteres_especiais(textos):
    """Passa os textos para maiúsculas e escapa os caracteres especiais do LaTeX."""
    return textos.str.upper().str.translate(CARACTERES_ESPECIAIS)


def remove_acentos(texto):
    """Remove os acentos e passa o texto para minúsculas."""
    texto = unicodedata.normalize('NFKD', texto)
    return texto.encode('ascii', 'ignore').decode().lower()


def casas_decimais(valor):
    """Casas decimais para mostrar o valor com 7 algarismos significativos."""
    if valor == 0:
        return 0
    mantissa, expoente = f'{abs(valor):.6e}'.split('e')
    algarismos = mantissa.replace('.', '').rstrip('0')
    return max(0, len(algarismos) - int(expoente) - 1)


def formatar_num(serie):
    """
    Por exemplo, 1234567 vira '1.234.567', com as mesmas casas decimais.
    Vazios continuam vazios.
    """
    casas = max((casas_decimais(valor) for valor in serie.dropna()), default=0)
    textos = serie.map(lambda valor: f'{valor:,.{casas}f}'.translate(str.maketrans(',.', '.,')))
    return textos.where(serie.notna())


def unico(serie):
    """Valor único da coluna. Avisa quando há mais de um."""
    valores = list(serie.unique())
    if len(valores) > 1:
        logger.warning('Expectativa era que unique(...) retornasse apenas um valor, '
                       'mas retornou:\n' + '\n'.join(valores))
    return ' '.join(valores)


def negrito(texto):
    """Coloca o texto em negrito no LaTeX."""
    return f'\\textbf{{ {texto} }}'


def le_tabela(caminho):
    """Lê uma tabela de `data/`, separada por tabulação."""
    return pd.read_csv(caminho, sep='\t', dtype=str, keep_default_na=False)


@contextmanager
def log(nome):
    """Mostra as mensagens de info no terminal e grava os avisos e erros em `logs/{nome}.log`."""
    log = Path('logs') / f'{nome}.log'
    log.parent.mkdir(exist_ok=True)
    log.write_text('')
    terminal = logging.StreamHandler(sys.stdout)
    terminal.addFilter(lambda registro: registro.levelno < logging.WARNING)
    arquivo = logging.FileHandler(log, encoding='utf-8', delay=True)
    arquivo.setLevel(logging.WARNING)
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s %(levelname)-5.5s [%(name)s] %(message)s',
        datefmt='%Y-%m-%dT%H:%M:%S%z',
        handlers=[terminal, arquivo],
    )
    logging.captureWarnings(True)
    try:
        yield
    except Exception:
        logger.exception('Erro na execução.')
        raise SystemExit(1)
    finally:
        if log.exists() and log.stat().st_size:
            logger.info(f'Verificar {log}.')
