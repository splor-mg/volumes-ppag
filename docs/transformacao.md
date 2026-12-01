As [bases baixadas](../datapackages.md) precisam ser transformadas para o formato usado nos volumes do PPAG:

```bash
task data
```

Esse comando roda o script `utils/python/trata_bancos.py`, que gera um arquivo em `data/` para cada tabela, separado por tabulação.

Em todas as tabelas, os textos passam para maiúsculas e têm os caracteres especiais do LaTeX tratados, e os números são formatados no padrão brasileiro (por exemplo, `1.234.567,89`).

## programas

Vem da base `planejamento_programa`. Na transformação, o script:

- tira os programas que foram criados e excluídos:

    | `programa_novo` | `programa_exclusao` | Onde aparecem |
    | --- | --- | --- |
    | N | N | Anexos I, II e III (se houver ações incluídas ou excluídas) |
    | N | S | Anexo III |
    | S | N | Anexos I, II e III |
    | S | S | São removidos da base |

- mantém só as colunas usadas nos volumes e tira as linhas repetidas;

- junta os códigos de ODS, programa, UO e órgão com a sua descrição (`código - DESCRIÇÃO`).

Pode haver mais de uma linha por programa, pois cada ODS, objetivo e diretriz ocupa uma linha.

**Exemplo**

| `programa_cod` | `area_tematica_cod` | `uo_cod` | `orgao_cod` | `setor` | `programa_exclusao` | `programa_novo` | `programa_desc` | `area_tematica_desc` | `objetivo_estrategico` | `diretriz_estrategica` | `uo_nome` | `orgao_nome` | `programa_objetivo` | `programa_justificativa_inclusao_exclusao` | `area_sumario` | `ods` | `programa` | `programa_sumario` | `uo` | `orgao` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 13 | 1521 | 1520 | UNISSETORIAL | N | N | MINAS ÍNTEGRA E TRANSPARENTE | TRANSPARÊNCIA, COMBATE À... | SER UM ESTADO SIMPLES... | PROMOVER MELHORA... | CONTROLADORIA-GERAL DO ESTADO | CONTROLADORIA-GERAL DO ESTADO | CONTRIBUIR PARA... |  | Transparência, Combate à... | 16 - PAZ, JUSTIÇA E... | 001 - MINAS ÍNTEGRA E TRANSPARENTE | 001 MINAS ÍNTEGRA E TRANSPARENTE | 1521 - CONTROLADORIA-GERAL... | 1520 - CONTROLADORIA-GERAL... |

## acoes

Vem da base `planejamento_acao`. Na transformação, o script:

- tira as ações excluídas de programas novos;

- mantém só as colunas usadas nos volumes;

- mantém o projeto estratégico só nas ações do IAG 1;

- junta os códigos de ação e UO com a sua descrição (`código - DESCRIÇÃO`);

- cria a coluna `tipo`, que marca as ações `INCLUÍDAS` e `EXCLUÍDAS` de programas que já existiam:

    | `acao_novo` | `acao_exclusao` | `tipo` |
    | --- | --- | --- |
    | N | N |  |
    | N | S | EXCLUÍDAS |
    | S | N | INCLUÍDAS |
    | S | S |  |

    Nas ações de programas novos ou excluídos, a coluna `tipo` fica vazia.

Nos Anexos I e II, cada ação ganha um quadro com título, IAG, projeto estratégico, UO, finalidade, produto, unidade de medida e público-alvo. Porém, esse quadro só aparece se a ação também tiver alguma linha em `territorios`.

Também é usado no Anexo III, nas ações incluídas e excluídas.

**Exemplo**

| `programa_cod` | `area_tematica_cod` | `uo_acao_cod` | `acao_cod` | `iag_cod` | `projeto_estrategico` | `programa_exclusao` | `programa_novo` | `acao_exclusao` | `acao_novo` | `uo_acao_nome` | `acao_desc` | `iag_desc` | `acao_finalidade` | `produto` | `unidade_medida` | `publico_alvo` | `acao_justificativa_inclusao_exclusao` | `acao` | `uo` | `tipo` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 21 | 11 | 4761 | 4946 | 0 |  | N | N | N | S | FUNDO ESTADUAL... | IMPLEMENTAÇÃO DE... | DEMAIS PROJETOS... | FINANCIAR PROJETOS... | FINANCIAMENTO DE OBRAS... | UNIDADE | ENTIDADES DIVERSAS... | CRIAR AÇÃO... | 4946 - IMPLEMENTAÇÃO... | 4761 - FUNDO... | INCLUÍDAS |

## indicadores

Vem da base `planejamento_indicador`. Na transformação, o script:

- formata o índice de referência, as previsões dos quatro anos e a data de apuração;

- preenche com `Em Apuração` os valores, as datas e as unidades de medida vazios;

- junta a descrição do indicador com a unidade de medida (`DESCRIÇÃO (UNIDADE)`);

- ordena os indicadores pela descrição, ignorando acentos.

É usado para criar a tabela "INDICADOR(ES) DO PROGRAMA", na página de cada programa nos volumes 1 e 2.

**Exemplo**

| `programa_cod` | `indicador_desc` | `unidade_medida` | `indice_referencia` | `previsao_ano0` | `previsao_ano1` | `previsao_ano2` | `previsao_ano3` | `indice_referencia_data_apuracao` | `indicador` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | PERCENTUAL... | PERCENTUAL | 85 | 85 | 85 | 85 | 85 | 30/06/2026 | PERCENTUAL... |

## territorios

Vem da base `planejamento_localizador`. Na transformação, o script:

- soma `vlr_meta_fisica_ano{i}` e `vlr_meta_orcamentaria_ano{i}` de cada ação, por região;

- acrescenta uma linha **`TOTAL`** para cada ação, em negrito;

- remove linhas com todos os valores zerados.

É usado para criar a tabela "METAS", abaixo do quadro de cada ação nos volumes 1 e 2.

**Exemplo**

| `area_tematica_cod` | `programa_cod` | `uo_acao_cod` | `acao_cod` | `regiao_geografica_intermediaria_desc` | `vlr_meta_fisica_ano0` | `vlr_meta_orcamentaria_ano0` | `vlr_meta_fisica_ano1` | `vlr_meta_orcamentaria_ano1` | `vlr_meta_fisica_ano2` | `vlr_meta_orcamentaria_ano2` | `vlr_meta_fisica_ano3` | `vlr_meta_orcamentaria_ano3` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 13 | 1 | 1521 | 4304 | ...Belo Horizonte | 150 | 2.006.584 | 150 | 2.028.584 | 150 | 2.050.584 | 150 | 2.072.584 |
| 13 | 1 | 1521 | 4304 | `\textbf{ TOTAL }` | `\textbf{ 150 }` | `\textbf{ 2.006.584 }` | `\textbf{ 150 }` | `\textbf{ 2.028.584 }` | `\textbf{ 150 }` | `\textbf{ 2.050.584 }` | `\textbf{ 150 }` | `\textbf{ 2.072.584 }` |

## despesas

Vem das bases `orcamento_despesa`, `orcamento_despesa_investimento` e `planejamento_programa`. Na transformação, o script:

- cria a coluna `despesa`, com o rótulo de cada linha. Esse rótulo vem do dicionário `DESPESAS`, já formatado para o LaTeX;

    ```python
    DESPESAS = {
        1: 'ORÇAMENTO FISCAL',
        2: r'\hspace{10pt} Despesas correntes',
        3: r'\hspace{10pt} Despesas de capital',
        4: 'ORÇAMENTO DE INVESTIMENTO DAS EMPRESAS CONTROLADAS PELO ESTADO',
        5: r'\textbf{TOTAL}',
    }
    ```

- soma a despesa da LOA (`vlr_loa_desp`) de cada programa em cinco linhas:

    | Linha | O que soma |
    | --- | --- |
    | ORÇAMENTO FISCAL | categorias 3, 4 e 9 |
    | Despesas correntes | categoria 3 |
    | Despesas de capital | categoria 4 |
    | ORÇAMENTO DE INVESTIMENTO... | base `orcamento_despesa_investimento` |
    | TOTAL | orçamento fiscal e orçamento de investimento |

- no programa `999`, deixa no orçamento fiscal só a reserva de contingência;

- acrescenta `vlr_meta_orcamentaria_ano{i}` dos três anos seguintes da base `planejamento_programa`, mas só na linha do total. Nas outras linhas, esses anos ficam como `-`.

Cada programa tem cinco linhas, uma para cada tipo de despesa.

É usado para criar a tabela "VALOR DO PROGRAMA NO ANO", na página de cada programa nos volumes 1 e 2.

**Exemplo**

| `programa_cod` | `despesa` | `vlr_loa_desp` | `vlr_meta_orcamentaria_ano1` | `vlr_meta_orcamentaria_ano2` | `vlr_meta_orcamentaria_ano3` |
| --- | --- | --- | --- | --- | --- |
| 1 | ORÇAMENTO FISCAL | 2.030.804 | - | - | - |
| 1 | `\hspace{10pt} Despesas correntes` | 507.007 | - | - | - |
| 1 | `\hspace{10pt} Despesas de capital` | 1.523.797 | - | - | - |
| 1 | ORÇAMENTO DE INVESTIMENTO... | 0 | - | - | - |
| 1 | `\textbf{TOTAL}` | `\textbf{ 2.030.804 }` | `\textbf{ 2.078.584 }` | `\textbf{ 2.100.584 }` | `\textbf{ 2.122.584 }` |

## sumario

Vem da base `planejamento_acao`. Na transformação, o script:

- mantém só as ações de programas e ações não excluídos;

- lista as UOs com o poder e o setor de governo de cada uma, sem repetir;

- ordena por poder, setor de governo e código da UO (o Executivo fica por último);

- junta o código da UO com o nome (`código - NOME`).

Define a estrutura do Anexo II: a ordem das UOs, as páginas de abertura de cada setor de governo e o sumário do pdf.

**Exemplo**

| `poder_desc` | `governo_setor` | `uo_acao_cod` | `uo_acao_nome` | `uo` | `uo_sumario` |
| --- | --- | --- | --- | --- | --- |
| LEGISLATIVO | ASSEMBLEIA LEGISLATIVA | 1011 | ASSEMBLEIA LEGISLATIVA... | 1011 - ASSEMBLEIA... | 1011 ASSEMBLEIA... |

## ficha_tecnica

Vem do arquivo `ficha_tecnica.xlsx` do datapackage de apoio. Na transformação, o script:

- ordena os servidores pela coluna `ordem`;

- mantém só o nome e o cargo.

Vira a página "FICHA TÉCNICA", no fim dos volumes 1 e 2.

**Exemplo** (fictício)

| `servidor` | `cargo` |
| --- | --- |
| Fulano de Tal | Diretor |
