Após [apagar as bases antigas](limpeza.md) e [baixar as novas](datapackages.md), o próximo passo é validar esses arquivos:

```bash
task tests
```

Esse comando roda o script `utils/tests/planejamento.py`, que testa as bases e registra os avisos em `logs/tests.log`.

## Indicadores com data de apuração, mas sem índice de referência

Na base `planejamento_indicador`, procura indicadores que têm data de apuração (`indice_referencia_data_apuracao`), mas não têm o índice de referência (`indice_referencia`).

O aviso lista o código do programa e a descrição de cada indicador encontrado.

## Programas sem ações

Procura programas da base `planejamento_programa` que não têm nenhuma ação na base `planejamento_acao`, incluindo os programas excluídos.

Sem ações, o programa não tem como ser classificado como unissetorial ou multissetorial. O aviso lista os códigos desses programas.

## Divergência de valores

Compara valores que deveriam ser iguais entre as bases. Desconsidera programas e ações excluídos.

| Teste | O que compara |
| --- | --- |
| Orçamento x Programa | soma de **`vlr_loa_desp`** das bases `orcamento_despesa` e `orcamento_despesa_investimento` com a soma de **`vlr_meta_orcamentaria_ano0`** da base `planejamento_programa` |
| Financeiro Programa x Ação | soma de **`vlr_meta_orcamentaria_ano{i}`** da base `planejamento_programa` com a soma de **`vlr_meta_orcamentaria_ano{i}`** da base `planejamento_acao` |
| Financeiro Ação x Localizador | soma de **`vlr_meta_orcamentaria_ano{i}`** da base `planejamento_acao` com a soma de **`vlr_meta_orcamentaria_ano{i}`** da base `planejamento_localizador` |
| Físico Ação x Localizador | soma de **`vlr_meta_fisica_ano{i}`** da base `planejamento_acao` com a soma de de **`vlr_meta_fisica_ano{i}`** da base `planejamento_localizador` |

O detalhe dessas divergências fica em `logs/divergencias_planejamento.csv`, com as colunas:

- `TESTE`: nome do teste;

- `CHAVE`: código do programa ou da ação;

- `ANO`: ano do valor;

- `VALOR_X` e `VALOR_Y`: valores comparados, na ordem do nome do teste (em Orçamento x Programa, X é o Orçamento e Y é o Programa);

- `DIFF`: diferença entre os dois valores (X - Y).
