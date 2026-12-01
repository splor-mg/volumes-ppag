"""
Tratamento das bases do PPO usadas nos volumes 1 e 2.
"""
import pandas as pd
from pathlib import Path

from utils.python.funcoes import (ANOS, CARACTERES_ESPECIAIS, corrige_caracteres_especiais,
                                   formatar_num, negrito, remove_acentos)

DESPESAS = {
    1: 'ORÇAMENTO FISCAL',
    2: r'\hspace{10pt} Despesas correntes',
    3: r'\hspace{10pt} Despesas de capital',
    4: 'ORÇAMENTO DE INVESTIMENTO DAS EMPRESAS CONTROLADAS PELO ESTADO',
    5: r'\textbf{TOTAL}',
}


def le_ppo(nome):
    """Lê uma base do PPO, com todas as colunas como texto."""
    return pd.read_csv(Path('datapackages/ppo/data') / f'{nome}.csv', dtype=str, keep_default_na=False)


def trata_programas():
    """Programas, sem os criados e excluídos na mesma revisão, com os títulos montados."""
    programas = le_ppo('planejamento_programa')
    programas = programas[~((programas['programa_exclusao'] == 'S') & (programas['programa_novo'] == 'S'))]
    textos = ['programa_desc', 'area_tematica_desc', 'objetivo_estrategico', 'diretriz_estrategica',
              'uo_nome', 'orgao_nome', 'programa_objetivo', 'programa_justificativa_inclusao_exclusao']
    tabela = programas[['programa_cod', 'area_tematica_cod', 'uo_cod', 'orgao_cod', 'setor',
                        'programa_exclusao', 'programa_novo'] + textos].copy()
    tabela[textos] = tabela[textos].apply(corrige_caracteres_especiais)
    tabela['area_sumario'] = programas['area_tematica_desc']

    ods = programas['ods_cod'] + ' - ' + programas['ods_titulo']
    tabela['ods'] = corrige_caracteres_especiais(ods.where(programas['ods_cod'] != '', ''))
    tabela = tabela.drop_duplicates()

    codigo = tabela['programa_cod'].astype(int).map('{:03}'.format)
    tabela['programa'] = codigo + ' - ' + tabela['programa_desc']
    tabela['programa_sumario'] = codigo + ' ' + tabela['programa_desc']
    tabela['uo'] = tabela['uo_cod'] + ' - ' + tabela['uo_nome']
    tabela['orgao'] = tabela['orgao_cod'] + ' - ' + tabela['orgao_nome']
    return tabela


def trata_acoes():
    """Ações, com os títulos montados e a coluna `tipo` de incluídas ou excluídas."""
    acoes = le_ppo('planejamento_acao')
    acoes = acoes[~((acoes['acao_exclusao'] == 'S') & (acoes['programa_novo'] == 'S') & (acoes['programa_exclusao'] == 'N'))]
    textos = ['uo_acao_nome', 'acao_desc', 'iag_desc', 'acao_finalidade', 'produto',
              'unidade_medida', 'publico_alvo', 'acao_justificativa_inclusao_exclusao']
    tabela = acoes[['programa_cod', 'area_tematica_cod', 'uo_acao_cod', 'acao_cod', 'iag_cod', 'projeto_estrategico',
                    'programa_exclusao', 'programa_novo', 'acao_exclusao', 'acao_novo'] + textos].copy()
    tabela[textos] = tabela[textos].apply(corrige_caracteres_especiais)

    tabela['projeto_estrategico'] = tabela['projeto_estrategico'].where(tabela['iag_cod'] == '1', '')
    tabela['acao'] = tabela['acao_cod'] + ' - ' + tabela['acao_desc']
    tabela['uo'] = tabela['uo_acao_cod'] + ' - ' + tabela['uo_acao_nome']

    existente = (tabela['programa_exclusao'] == 'N') & (tabela['programa_novo'] == 'N')
    incluida = existente & (tabela['acao_novo'] == 'S') & (tabela['acao_exclusao'] == 'N')
    excluida = existente & (tabela['acao_exclusao'] == 'S') & (tabela['acao_novo'] == 'N')
    tabela['tipo'] = ''
    tabela.loc[incluida, 'tipo'] = 'INCLUÍDAS'
    tabela.loc[excluida, 'tipo'] = 'EXCLUÍDAS'
    return tabela


def trata_indicadores():
    """Indicadores formatados e ordenados pela descrição."""
    indicadores = le_ppo('planejamento_indicador')
    textos = ['indicador_desc', 'unidade_medida']
    tabela = indicadores[['programa_cod'] + textos].copy()
    tabela[textos] = tabela[textos].apply(corrige_caracteres_especiais)

    numeros = ['indice_referencia'] + [f'previsao_ano{i}' for i in range(len(ANOS))]
    for coluna in numeros:
        tabela[coluna] = pd.to_numeric(indicadores[coluna], errors='coerce').map(
            lambda valor: formatar_num(pd.Series([valor])).iloc[0])
    data = pd.to_datetime(indicadores['indice_referencia_data_apuracao'], errors='coerce')
    tabela['indice_referencia_data_apuracao'] = data.dt.strftime('%d/%m/%Y')
    tabela = tabela.fillna('Em Apuração')
    tabela['unidade_medida'] = tabela['unidade_medida'].replace('', 'Em Apuração')

    tabela['indicador'] = tabela['indicador_desc'] + ' (' + tabela['unidade_medida'] + ')'
    return tabela.sort_values('indicador_desc', key=lambda coluna: coluna.map(remove_acentos), kind='stable')


def trata_territorios():
    """Metas física e financeira de cada ação por região, com uma linha de total."""
    localizadores = le_ppo('planejamento_localizador')

    valores = []
    for i in range(len(ANOS)):
        valores += [f'vlr_meta_fisica_ano{i}', f'vlr_meta_orcamentaria_ano{i}']
    localizadores[valores] = localizadores[valores].apply(pd.to_numeric, errors='coerce')

    chave = ['area_tematica_cod', 'programa_cod', 'uo_acao_cod', 'acao_cod']
    regiao = 'regiao_geografica_intermediaria_desc'
    regioes = localizadores.groupby(chave + [regiao], as_index=False)[valores].sum()
    regioes[regiao] = regioes[regiao].str.translate(CARACTERES_ESPECIAIS)
    totais = localizadores.groupby(chave, as_index=False)[valores].sum()
    totais[regiao] = negrito('TOTAL')

    territorios = pd.concat([regioes, totais])
    territorios = territorios[territorios[valores].abs().sum(axis=1) > 0]
    territorios[valores] = territorios[valores].apply(formatar_num)

    total = territorios[regiao] == negrito('TOTAL')
    territorios.loc[total, valores] = territorios.loc[total, valores].map(negrito)
    return territorios[chave + [regiao] + valores]


def trata_despesas():
    """Despesas de cada programa nas cinco linhas da tabela de valores."""
    despesa = le_ppo('orcamento_despesa')
    despesa['despesa'] = despesa['categoria_cod'].map({'4': 3, '9': 1}).fillna(2).astype(int)
    investimento = le_ppo('orcamento_despesa_investimento')
    investimento['despesa'] = 4
    orcamento = pd.concat([despesa, investimento])
    orcamento['vlr_loa_desp'] = orcamento['vlr_loa_desp'].astype(float)

    despesas = orcamento.pivot_table(index='programa_cod', columns='despesa',
                                     values='vlr_loa_desp', aggfunc='sum', fill_value=0)
    despesas = despesas.reindex(columns=[1, 2, 3, 4], fill_value=0)
    despesas[5] = despesas.sum(axis=1)
    fiscal = despesas.index != '999'
    despesas.loc[fiscal, 1] += despesas.loc[fiscal, 2] + despesas.loc[fiscal, 3]
    despesas = despesas.stack().rename('vlr_loa_desp').reset_index()

    planejamento = le_ppo('planejamento_programa')
    planejamento = planejamento[planejamento['programa_exclusao'] == 'N']
    seguintes = [f'vlr_meta_orcamentaria_ano{i}' for i in range(1, len(ANOS))]
    planejamento[seguintes] = planejamento[seguintes].astype(float)
    total = despesas['despesa'] == 5
    for coluna in seguintes:
        meta = planejamento.groupby('programa_cod')[coluna].mean()
        despesas[coluna] = despesas['programa_cod'].map(meta).where(total)

    colunas = ['vlr_loa_desp'] + seguintes
    despesas[colunas] = despesas[colunas].apply(formatar_num).fillna('-')
    despesas.loc[total, colunas] = despesas.loc[total, colunas].map(negrito)
    despesas['despesa'] = despesas['despesa'].map(DESPESAS)
    return despesas[['programa_cod', 'despesa'] + colunas]


def trata_sumario():
    """UOs vigentes, ordenadas por poder, setor de governo e código."""
    acoes = le_ppo('planejamento_acao')
    acoes = acoes[(acoes['programa_exclusao'] == 'N') & (acoes['acao_exclusao'] == 'N')]
    sumario = acoes[['poder_desc', 'governo_setor', 'uo_acao_cod', 'uo_acao_nome']].drop_duplicates()
    sumario = sumario.sort_values(['poder_desc', 'governo_setor', 'uo_acao_cod'],
                                  key=lambda coluna: coluna == 'EXECUTIVO' if coluna.name == 'poder_desc' else coluna)
    sumario['uo'] = sumario['uo_acao_cod'] + ' - ' + sumario['uo_acao_nome']
    sumario['uo_sumario'] = sumario['uo_acao_cod'] + ' ' + sumario['uo_acao_nome']
    return sumario


def trata_ficha_tecnica():
    """Nome e cargo dos servidores da ficha técnica, na ordem da planilha."""
    ficha = pd.read_excel(Path('datapackages/apoio/data-raw') / 'ficha_tecnica.xlsx').sort_values('ordem')
    ficha = ficha[['servidor', 'cargo']]
    for coluna in ficha.columns:
        ficha[coluna] = ficha[coluna].str.strip()
    return ficha


if __name__ == '__main__':
    TABELAS = {
        'programas': trata_programas,
        'indicadores': trata_indicadores,
        'despesas': trata_despesas,
        'acoes': trata_acoes,
        'territorios': trata_territorios,
        'sumario': trata_sumario,
        'ficha_tecnica': trata_ficha_tecnica,
    }
    print('-- Gerando dados em data/ ...')
    Path('data').mkdir(exist_ok=True)
    try:
        for nome, trata in TABELAS.items():
            trata().to_csv(f'data/{nome}.txt', sep='\t', index=False)
    except Exception:
        print('!- Verificar logs/data.log ...')
        raise
