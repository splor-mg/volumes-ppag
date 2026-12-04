"""
Programas e ações, comuns aos volumes 1 e 2.
"""
from utils.python.funcoes import ANOS, negrito, unico
from utils.python.trata_bancos import DESPESAS


def prepara_programa(planejamento, indicadores, despesas, programa_cod, area_cod):
    """Dados do programa: quadro do programa, tabela de indicadores e tabela de valores."""
    programa = planejamento[(planejamento['programa_cod'] == programa_cod)
                            & (planejamento['area_tematica_cod'] == area_cod)]

    areas = []
    for area in programa['area_tematica_desc'].unique():
        objetivos = programa.loc[programa['area_tematica_desc'] == area, 'objetivo_estrategico']
        areas.append({'nome': area, 'objetivos': objetivos.unique()})

    linhas = []
    for _, indicador in indicadores[indicadores['programa_cod'] == programa_cod].iterrows():
        linhas.append({
            'nome': indicador['indicador'],
            'data': indicador['indice_referencia_data_apuracao'],
            'indice': indicador['indice_referencia'],
            'valores': [indicador[f'previsao_ano{i}'] for i in range(len(ANOS))],
        })

    orcamento = []
    for _, despesa in despesas[despesas['programa_cod'] == programa_cod].iterrows():
        orcamento.append({
            'rotulo': despesa['despesa'],
            'total': despesa['despesa'] == DESPESAS[5],
            'valores': [despesa['vlr_loa_desp']] + [despesa[f'vlr_meta_orcamentaria_ano{i}'] for i in range(1, len(ANOS))],
        })

    return {
        'titulo': unico(programa['programa']),
        'sumario': unico(programa['programa_sumario']),
        'setor': unico(programa['setor']),
        'area': unico(programa['area_tematica_desc']),
        'uo': unico(programa['uo']),
        'objetivo': unico(programa['programa_objetivo']),
        'ods': programa['ods'].unique(),
        'areas': areas,
        'diretrizes': programa['diretriz_estrategica'].unique(),
        'indicadores': linhas,
        'valores': orcamento,
    }


def prepara_acao(acoes, territorios, area_cod, programa_cod, uo_cod, acao_cod):
    """Dados da ação: quadro da ação e tabela de metas."""
    territorio = territorios[(territorios['area_tematica_cod'] == area_cod)
                             & (territorios['programa_cod'] == programa_cod)
                             & (territorios['acao_cod'] == acao_cod)
                             & (territorios['uo_acao_cod'] == uo_cod)]
    descricao = None
    if len(territorio):
        acao = acoes[(acoes['area_tematica_cod'] == area_cod)
                     & (acoes['programa_cod'] == programa_cod)
                     & (acoes['acao_cod'] == acao_cod)
                     & (acoes['uo_acao_cod'] == uo_cod)]
        descricao = {
            'titulo': unico(acao['acao']),
            'iag': unico(acao['iag_desc']),
            'projeto': unico(acao['projeto_estrategico']),
            'uo': unico(acao['uo']),
            'finalidade': unico(acao['acao_finalidade']),
            'produto': unico(acao['produto']),
            'unidade': unico(acao['unidade_medida']),
            'publico': unico(acao['publico_alvo']),
        }

    linhas = []
    for _, linha in territorio.iterrows():
        valores = []
        for i in range(len(ANOS)):
            valores += [linha[f'vlr_meta_fisica_ano{i}'], linha[f'vlr_meta_orcamentaria_ano{i}']]
        regiao = linha['regiao_geografica_intermediaria_desc']
        linhas.append({'regiao': regiao, 'total': regiao == negrito('TOTAL'), 'valores': valores})

    return {'descricao': descricao, 'territorios': linhas}
