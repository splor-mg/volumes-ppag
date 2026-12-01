"""
Funções auxiliares comuns aos volumes.
"""
import sys
import unicodedata
import pandas as pd
from pathlib import Path

ANOS = Path('utils/anos.txt').read_text().split()
PPAG = Path('utils/ppag.txt').read_text().strip()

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
        print('Warning: Expectativa era que unique(...) retornasse apenas um valor, '
              'mas retornou:\n' + '\n'.join(valores), file=sys.stderr)
    return ' '.join(valores)


def negrito(texto):
    """Coloca o texto em negrito no LaTeX."""
    return f'\\textbf{{ {texto} }}'


def le_tabela(caminho):
    """Lê uma tabela de `data/`, separada por tabulação."""
    return pd.read_csv(caminho, sep='\t', dtype=str, keep_default_na=False)
