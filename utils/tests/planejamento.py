"""
Confere as bases do PPO:

- indicadores com data de apuração e sem índice de referência
- programas sem ações
- orçamento (fiscal e investimento) x programa, no exercício
- programa x ação, financeiro
- ação x localizador, financeiro e físico

As divergências de valores ficam em `logs/divergencias_planejamento.csv`.
"""
import logging
import pandas as pd

from utils.python.funcoes import ANOS, log
from utils.python.trata_bancos import le_ppo

FINANCEIRO = [f'vlr_meta_orcamentaria_ano{i}' for i in range(len(ANOS))]
FISICO = [f'vlr_meta_fisica_ano{i}' for i in range(len(ANOS))]

logger = logging.getLogger(__spec__.name)


def soma(banco, chave, colunas):
    """Soma os valores das colunas para cada código da chave."""
    valores = banco[colunas].apply(pd.to_numeric, errors='coerce')
    valores.columns = ANOS[:len(colunas)]
    return valores.groupby(banco[chave]).sum()


def compara(teste, x, y):
    """Compara duas tabelas somadas por `soma` e lista as divergências."""
    x, y = x.align(y, fill_value=0)
    diferenca = x.round(2) - y.round(2)
    divergencias = pd.DataFrame({
        'VALOR_X': x.stack(),
        'VALOR_Y': y.stack(),
        'DIFF': diferenca.stack(),
    }).reset_index()
    divergencias.columns = ['CHAVE', 'ANO', 'VALOR_X', 'VALOR_Y', 'DIFF']
    divergencias.insert(0, 'TESTE', teste)
    return divergencias[divergencias['DIFF'] != 0]


with log('tests'):
    logger.info('Testando as bases do PPO')

    # Indicadores com data de apuração e sem índice de referência
    indicadores = le_ppo('planejamento_indicador')
    data = pd.to_datetime(indicadores['indice_referencia_data_apuracao'], errors='coerce')
    sem_indice = indicadores[data.notna() & (indicadores['indice_referencia'] == '')]
    if len(sem_indice):
        linhas = ('  PROGRAMA: ' + sem_indice['programa_cod']
                  + ' IND: ' + sem_indice['indicador_desc'])
        logger.warning('Existe data de apuração do indicador mas não há valor do '
                       'Índice de Referência:\n' + '\n'.join(linhas.unique()))

    # Programas sem ações (inclusive excluídos)
    todos_programas = le_ppo('planejamento_programa')['programa_cod']
    sem_acoes = todos_programas[~todos_programas.isin(le_ppo('planejamento_acao')['programa_cod'])]
    if len(sem_acoes):
        logger.warning('Há programas que não possuem ações, assim não tem classificação entre '
                       f'unissetorial/multissetorial. É o caso de {", ".join(sem_acoes.unique())}')

    # Divergências de valores (só programas e ações não excluídos)
    programas = le_ppo('planejamento_programa')
    programas = programas[programas['programa_exclusao'] == 'N']
    acoes = le_ppo('planejamento_acao')
    acoes = acoes[(acoes['programa_exclusao'] == 'N') & (acoes['acao_exclusao'] == 'N')]
    localizadores = le_ppo('planejamento_localizador')
    orcamento = pd.concat([le_ppo('orcamento_despesa'), le_ppo('orcamento_despesa_investimento')])
    valor_programa = programas[['programa_cod'] + FINANCEIRO].drop_duplicates()

    divergencias = pd.concat([
        # Orçamento (fiscal e investimento) x programa, no exercício
        compara('Orçamento x Programa',
                soma(orcamento, 'programa_cod', ['vlr_loa_desp']),
                soma(valor_programa, 'programa_cod', FINANCEIRO[:1])),
        # Programa x ação, financeiro
        compara('Financeiro Programa x Ação',
                soma(valor_programa, 'programa_cod', FINANCEIRO),
                soma(acoes, 'programa_cod', FINANCEIRO)),
        # Ação x localizador, financeiro e físico
        compara('Financeiro Ação x Localizador',
                soma(acoes, 'acao_cod', FINANCEIRO),
                soma(localizadores, 'acao_cod', FINANCEIRO)),
        compara('Físico Ação x Localizador',
                soma(acoes, 'acao_cod', FISICO),
                soma(localizadores, 'acao_cod', FISICO)),
    ])
    if len(divergencias):
        divergencias.to_csv('logs/divergencias_planejamento.csv', index=False)
        for teste, quantidade in divergencias['TESTE'].value_counts(sort=False).items():
            logger.warning(f'{quantidade} divergências em {teste}. '
                           'Ver logs/divergencias_planejamento.csv')
