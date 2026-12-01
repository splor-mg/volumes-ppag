"""
Programas e ações de cada volume: por área temática (anexo 1), por UO (anexo 2)
e incluídos ou excluídos (anexo III).
"""
from pathlib import Path

from utils.python.funcoes import le_tabela, unico
from utils.python.programas import prepara_acao, prepara_programa

DADOS = Path('data')
PROGRAMAS = le_tabela(DADOS / 'programas.txt')
ACOES = le_tabela(DADOS / 'acoes.txt')
INDICADORES = le_tabela(DADOS / 'indicadores.txt')
DESPESAS = le_tabela(DADOS / 'despesas.txt')
TERRITORIOS = le_tabela(DADOS / 'territorios.txt')
SUMARIO = le_tabela(DADOS / 'sumario.txt')

PLANEJAMENTO = PROGRAMAS[PROGRAMAS['programa_exclusao'] == 'N']
VIGENTES = ACOES[(ACOES['programa_exclusao'] == 'N') & (ACOES['acao_exclusao'] == 'N')]


def prepara_anexo1():
    """Programas do Anexo I, por área temática, com as suas UOs e ações."""
    areas = set()
    programas = []
    sumario = PLANEJAMENTO[['area_tematica_cod', 'programa_cod', 'area_sumario']]
    sumario = sumario.drop_duplicates().sort_values('area_sumario', kind='stable')
    for _, linha in sumario.iterrows():
        area_cod = linha['area_tematica_cod']
        programa_cod = linha['programa_cod']
        programa = prepara_programa(PLANEJAMENTO, INDICADORES, DESPESAS, programa_cod, area_cod)

        acoes_programa = VIGENTES[(VIGENTES['area_tematica_cod'] == area_cod)
                                  & (VIGENTES['programa_cod'] == programa_cod)]
        uos = []
        for uo_cod in acoes_programa['uo_acao_cod'].unique():
            acoes_uo = acoes_programa[acoes_programa['uo_acao_cod'] == uo_cod]
            uos.append({
                'titulo': unico(acoes_uo['uo']),
                'acoes': [prepara_acao(VIGENTES, TERRITORIOS, area_cod, programa_cod, uo_cod, acao_cod)
                          for acao_cod in acoes_uo['acao_cod'].unique()],
            })

        programa.update({
            'nova_area': linha['area_sumario'] not in areas,
            'area_sumario': linha['area_sumario'],
            'uos': uos,
        })
        areas.add(linha['area_sumario'])
        programas.append(programa)
    return programas


def prepara_anexo2():
    """UOs do Anexo II, por setor de governo, com os seus programas e ações."""
    setores = set()
    uos = []
    for _, linha in SUMARIO.iterrows():
        setor = linha['governo_setor']
        uo_cod = linha['uo_acao_cod']
        uos_setor = SUMARIO[SUMARIO['governo_setor'] == setor].drop_duplicates('uo_acao_cod')

        programas = []
        acoes_uo = VIGENTES[VIGENTES['uo_acao_cod'] == uo_cod]
        for programa_cod in acoes_uo['programa_cod'].unique():
            area_cod = unico(PLANEJAMENTO.loc[PLANEJAMENTO['programa_cod'] == programa_cod, 'area_tematica_cod'])
            programa = prepara_programa(PLANEJAMENTO, INDICADORES, DESPESAS, programa_cod, area_cod)
            acoes_programa = acoes_uo[(acoes_uo['area_tematica_cod'] == area_cod)
                                      & (acoes_uo['programa_cod'] == programa_cod)]
            programa['acoes'] = [prepara_acao(VIGENTES, TERRITORIOS, area_cod, programa_cod, uo_cod, acao_cod)
                                 for acao_cod in acoes_programa['acao_cod'].unique()]
            programas.append(programa)

        uos.append({
            'novo_setor': setor not in setores,
            'setor': setor,
            'uos_setor': list(zip(uos_setor['uo_acao_cod'], uos_setor['uo_acao_nome'])),
            'sumario': linha['uo_sumario'],
            'titulo': linha['uo'],
            'programas': programas,
        })
        setores.add(setor)
    return uos


def prepara_anexo3():
    """Programas incluídos, programas excluídos e ações incluídas ou excluídas do Anexo III."""
    programas = PROGRAMAS.drop_duplicates('programa_cod')
    alterados = ACOES.loc[ACOES['tipo'] != '', 'programa_cod']
    partes = [
        (programas['programa_novo'] == 'S', ['']),
        (programas['programa_exclusao'] == 'S', ['']),
        (programas['programa_cod'].isin(alterados), ['EXCLUÍDAS', 'INCLUÍDAS']),
    ]

    anexo3 = []
    for filtro, tipos in partes:
        parte = []
        for _, programa in programas[filtro].iterrows():
            acoes_programa = ACOES[(ACOES['programa_cod'] == programa['programa_cod']) & ACOES['tipo'].isin(tipos)]
            uos = []
            for uo_cod in acoes_programa['uo_acao_cod'].unique():
                acoes_uo = acoes_programa[acoes_programa['uo_acao_cod'] == uo_cod]
                lista = []
                for tipo in tipos:
                    acoes_tipo = acoes_uo[acoes_uo['tipo'] == tipo]
                    for i, (_, acao) in enumerate(acoes_tipo.iterrows()):
                        lista.append({
                            'titulo': acao['acao'],
                            'finalidade': acao['acao_finalidade'],
                            'justificativa': acao['acao_justificativa_inclusao_exclusao'],
                            'tipo': tipo,
                            'novo_tipo': i == 0,
                            'segundo_tipo': i == 0 and len(lista) > 0,
                        })
                uos.append({'titulo': unico(acoes_uo['uo']), 'acoes': lista})
            parte.append({
                'titulo': programa['programa'],
                'setor': programa['setor'],
                'orgao': programa['orgao'],
                'objetivo': programa['programa_objetivo'],
                'justificativa': programa['programa_justificativa_inclusao_exclusao'],
                'uos': uos,
            })
        anexo3.append(parte)
    return anexo3
