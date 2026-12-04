# Visão geral

Com os [dados transformados](../transformacao.md) em `data/`, gere os volumes:

```bash
task v1
task v2
```

Cada comando gera um volume em `pdf/` (`volume1.pdf` e `volume2.pdf`). Se der algum erro durante a execução, verifique `logs/volumeN.log`.

Os dois volumes são gerados da mesma forma, e só mudam os dados e o template de cada um.

O fluxo é executado ao rodar o script `volumeN/jinja2/volumeN.py` (ou as _tasks_):

```mermaid
flowchart LR
    A["data/*.txt"] --> S1
    subgraph S1["1. Estrututrar os dados"]
        direction TB
        B["volumes.py<br>prepara_anexo1()<br>prepara_anexo2()<br>prepara_anexo3()"] -. usa .-> C["programas.py<br>prepara_programa()<br>prepara_acao()"]
    end
    S1 --> S2
    subgraph S2["2. Gera o LaTeX"]
        direction TB
        D["latex.py<br>renderiza()"] --> E["aux_files/volumeN.tex"]
    end
    S2 --> S3
    subgraph S3["3. Gera o pdf"]
        direction TB
        F["latex.py<br>compila()"] --> G["pdf/volumeN.pdf"]
    end
```

## volumes.py

Fica em `utils/python/` e monta a estrutura de cada anexo: o que aparece e em que ordem.

### prepara_anexo1

Monta o **Anexo I**, organizado por área temática:

- lista os pares de área temática e programa de `programas.txt` e ordena pelo nome da área;

- para cada par, chama [`prepara_programa()`](#prepara_programa), que devolve um dicionário com os dados do programa;

- separa as ações não excluídas do programa naquela área e agrupa por UO. Para cada ação, chama [`prepara_acao()`](#prepara_acao);

- acrescenta três campos ao dicionário do programa:

    - `nova_area`: se é o primeiro programa da área, para o template abrir a página da área;

    - `area_sumario`: o nome da área no sumário;

    - `uos`: a lista de UOs do programa, cada uma com o título e a lista das suas ações, montadas por `prepara_acao()`.

Devolve uma lista de programas, na ordem do volume.

**Exemplo**

```yaml
  # campos de prepara_programa()
- titulo: 043 - DESJUDICIALIZA MINAS
  sumario: 043 DESJUDICIALIZA MINAS
  setor: UNISSETORIAL
  area: ADVOCACIA-GERAL
  uo: 1081 - ADVOCACIA GERAL DO ESTADO
  objetivo: PROMOVER A UTILIZAÇÃO DE MÉTODOS...
  ods:
    - 16 - PAZ, JUSTIÇA E INSTITUIÇÕES EFICAZES
  areas:
    - nome: ADVOCACIA-GERAL
      objetivos:
        - AUMENTAR A SEGURANÇA E A SENSAÇÃO DE...
        - ...
  diretrizes:
    - ALCANÇAR MENOR NÍVEL DE JUDICIALIZAÇÃO DE...
    - ...
  indicadores:
    - nome: TAXA DE IINCREMENTO DE NOVAS CITAÇÕES (TAXA)
      data: 26/08/2026
      indice: '5'
      valores: ['5', '5', '5', '5']
  valores:
    - rotulo: ORÇAMENTO FISCAL
      total: false
      valores: ['396.000', '-', '-', '-']
    - ...

  # campos acrescentados por prepara_anexo1()
  nova_area: true
  area_sumario: Advocacia-Geral
  uos:
    - titulo: 1081 - ADVOCACIA GERAL DO ESTADO
      acoes:
        # campos de prepara_acao()
        - descricao:
            titulo: 1010 - FOMENTO À UTILIZAÇÃO DE MÉTODOS...
            iag: DEMAIS PROJETOS E ATIVIDADES
            projeto: ''
            uo: 1081 - ADVOCACIA GERAL DO ESTADO
            finalidade: ESTRUTURAR E EXECUTAR A POLÍTICA DE...
            produto: TERMO DE ENCERRAMENTO
            unidade: UNIDADE
            publico: PESSOAS FÍSICAS OU JURÍDICAS EM LITÍGIO...
          territorios:
            - regiao: Região Intermediária de Belo Horizonte
              total: false
              valores: ['48', '36.000', ...]
            - regiao: \textbf{ TOTAL }
              total: true
              valores: ['\textbf{ 48 }', '\textbf{ 36.000 }', ...]
        - ...
```

### prepara_anexo2

Monta o **Anexo II**, organizado por setor de governo e UO.

Na execução, a função percorre as UOs na ordem de `sumario.txt` e, para cada uma:

- lista as UOs do mesmo setor, para a página de abertura do setor;

- separa os programas que têm ações não excluídas na UO. Para cada programa, chama [`prepara_programa()`](#prepara_programa), que devolve um dicionário com os dados do programa;

- acrescenta ao dicionário do programa o campo `acoes`, com as ações da UO nesse programa, montado por [`prepara_acao()`](#prepara_acao);

- monta a UO com:

    - `novo_setor`: se é a primeira UO do setor, para o template abrir a página do setor;

    - `setor` e `uos_setor`: o nome do setor e a lista das suas UOs;

    - `sumario` e `titulo`: o nome da UO no sumário e no título;

    - `programas`: a lista de programas da UO, cada um com as suas ações.

Devolve uma lista de UOs, na ordem do volume.

**Exemplo**

```yaml
# campos montados por prepara_anexo2()
- novo_setor: true
  setor: ASSEMBLEIA LEGISLATIVA
  uos_setor:
    - ['1011', ASSEMBLEIA LEGISLATIVA DO ESTADO DE MINAS...]
    - ['2361', INSTITUTO DE PREVIDÊNCIA DO LEGISLATIVO...]
    - ...
  sumario: 1011 ASSEMBLEIA LEGISLATIVA DO ESTADO DE...
  titulo: 1011 - ASSEMBLEIA LEGISLATIVA DO ESTADO DE...
  programas:
    # campos de prepara_programa()
    - titulo: 729 - PROCESSO LEGISLATIVO
      sumario: 729 PROCESSO LEGISLATIVO
      setor: UNISSETORIAL
      area: OUTROS PODERES
      uo: 1011 - ASSEMBLEIA LEGISLATIVA DO ESTADO DE...
      objetivo: LEGISLAR SOBRE MATÉRIA LEGISLATIVA DE...
      ods:
        - 1 - ERRADICAÇÃO DA POBREZA
        - ...
      areas:
        - nome: OUTROS PODERES
          objetivos:
            - NÃO HÁ OBJETIVO ESTRATÉGICO VINCULADO.
      diretrizes:
        - NÃO HÁ DIRETRIZ ESTRATÉGICA VINCULADA
      indicadores: []
      valores:
        - rotulo: ORÇAMENTO FISCAL
          total: false
          valores: [1.817.927.379, '-', '-', '-']
        - ...

      acoes:
        # campos de prepara_acao()
        - descricao:
            titulo: 4239 - ELABORAÇÃO LEGISLATIVA E ACOMPANHAMENTO...
            iag: DEMAIS PROJETOS E ATIVIDADES
            projeto: ''
            uo: 1011 - ASSEMBLEIA LEGISLATIVA DO ESTADO DE...
            finalidade: PROPORCIONAR A PRODUÇÃO DE NORMAS ADEQUADAS...
            produto: LEGISLAÇÃO ESTADUAL PUBLICADA
            unidade: LEGISLAÇÃO
            publico: POPULAÇÃO MINEIRA
          territorios:
            - regiao: Estadual
              total: false
              valores: ['1', 1.817.927.379, ...]
            - regiao: \textbf{ TOTAL }
              total: true
              valores: ['\textbf{ 1 }', '\textbf{ 1.817.927.379 }', ...]
        - ...
    - ...
```

### prepara_anexo3

Monta o **Anexo III**, com os programas e as ações incluídos e excluídos.

Na execução, a função monta três partes:

| Parte | Programas | Ações |
| --- | --- | --- |
| Programas incluídos | `programa_novo == S` | todas |
| Programas excluídos | `programa_exclusao == S` | todas |
| Ações incluídas ou excluídas de programas existentes | todos com ações incluídas ou excluídas | `tipo` igual a `INCLUÍDAS` ou `EXCLUÍDAS` |

Para cada programa da parte, a função monta um dicionário com:

- `titulo`, `setor`, `orgao`, `objetivo` e `justificativa` do programa;

- `uos`: a lista de UOs do programa, cada uma com o título e a lista das suas ações, com:

    - `titulo`, `finalidade`, `justificativa` e `tipo`;

    - `novo_tipo`: se é a primeira ação do tipo na UO, para o template escrever o subtítulo "AÇÕES EXCLUÍDAS" ou "AÇÕES INCLUÍDAS";

    - `segundo_tipo`: se é a primeira ação do segundo tipo na UO, para o template dar um espaço antes do segundo subtítulo.

Devolve uma lista com as três partes, e cada parte é uma lista de programas.

**Exemplo**

```yaml
- titulo: 099 - DESENVOLVIMENTO DA INFRAESTRUTURA...
  setor: UNISSETORIAL
  orgao: 1300 - SECRETARIA DE ESTADO DE INFRAESTRUTURA...
  objetivo: DIRECIONAR INVESTIMENTOS PARA INFRAESTRUTURA...
  justificativa: ''
  uos:
    - titulo: 1301 - SECRETARIA DE ESTADO DE INFRAESTRUTURA...
      acoes:
        - titulo: 1035 - REQUALIFICAÇÃO URBANA E AMBIENTAL...
          finalidade: PROMOVER A MELHORIA SANITÁRIA E A QUALIDADE...
          justificativa: A SOLICITAÇÃO DE CANCELAMENTO DA AÇÃO 1035...
          tipo: EXCLUÍDAS
          novo_tipo: true
          segundo_tipo: false
        - ...
- ...
```

## programas.py

Fica em `utils/python/` e monta os dicionários de um programa e de uma ação, usados por [`prepara_anexo1()`](#prepara_anexo1) e [`prepara_anexo2()`](#prepara_anexo2).

### prepara_programa

Recebe os programas, os indicadores, as despesas e os códigos do programa e da área temática.

Junta num dicionário tudo o que aparece na página de um programa: quadro do programa, tabela de indicadores e tabela de valores.

| Campo | Vem de | Aparece em |
| --- | --- | --- |
| `titulo`, `setor`, `area`, `uo`, `objetivo`, `ods`, `areas` e `diretrizes` | `programas.txt` | quadro do programa |
| `sumario` | `programas.txt` | sumário do pdf |
| `indicadores` | `indicadores.txt` | tabela "INDICADOR(ES) DO PROGRAMA" |
| `valores` | `despesas.txt` | tabela "VALOR DO PROGRAMA NO ANO" |

### prepara_acao

Recebe as ações, os territórios e os códigos da área temática, do programa, da UO e da ação.

Junta num dicionário tudo o que aparece de uma ação: quadro da ação e tabela de metas.

| Campo | Vem de | Aparece em |
| --- | --- | --- |
| `descricao`: `titulo`, `iag`, `projeto`, `uo`, `finalidade`, `produto`, `unidade` e `publico` | `acoes.txt` | quadro da ação |
| `territorios`: `regiao`, `total` e `valores` | `territorios.txt` | tabela "METAS" |

Se a ação não tiver nenhuma linha em `territorios.txt`, a `descricao` fica vazia e o quadro da ação não aparece.
