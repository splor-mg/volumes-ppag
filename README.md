# PPAG

Este projeto gera os volumes em pdf do [Plano Plurianual de Ação Governamental - PPAG](https://www.mg.gov.br/planejamento/pagina/planejamento-e-orcamento/plano-plurianual-de-acao-governamental-ppag/plano-plurianual-de-acao):

- Volume I: Anexo I - Programas e Ações por Área Temática

- Volume II: Anexo II - Programas e Ações por Setor de Governo e Anexo III - Programas e Ações Incluídos e Excluídos


## Estrutura

```bash
datapackages/        bases de dados baixadas pelo dpm (ppo e apoio)
data/                dados dos volumes 1 e 2 (*.txt), gerados por utils/python/trata_bancos.py
volumeN/jinja2/      template LaTeX e script que gera o pdf do volume
utils/python/        funções compartilhadas (tratamento, formatação e LaTeX) e comandos reset/latex
utils/tests/         conferência dos valores entre as bases do PPO
utils/jinja2/        templates compartilhados entre os volumes
utils/anos.txt       anos do ciclo do PPAG
utils/ppag.txt       período exibido nas capas dos volumes
utils/capaPPAG.pdf   capa dos volumes
checks/              testes de comparação (diferenças geradas em checks/diff/)
```


## Requerimentos

- Python 3.11 ou mais recente e [Poetry](https://python-poetry.org/).

Para instalar as dependências do Python e o LaTeX:

```bash
poetry install
poetry run task latex
```

O LaTeX ([TinyTeX](https://yihui.org/tinytex/)) e os pacotes usados pelos volumes são instalados em `.venv/tinytex`, com a versão do TinyTeX e a data do repositório do CTAN fixadas em `utils/python/utils.py`.

As tarefas ficam em `pyproject.toml` e rodam com `poetry run task <tarefa>`. Para listar todas: `poetry run task --list`.


## Atualização de informações

1. Atualizar os anos em `utils/anos.txt` e o período em `utils/ppag.txt`.

2. Atualizar as capas em `utils/capaPPAG.pdf`

3. Atualizar o ano e o hash do repositório do PPO em `data.toml`.

4. Demandar a atualização de `ficha_tecnica` no datapackage `apoio`.


## Geração dos pdfs

1. Remover os arquivos gerados anteriormente (datapackages, data, pdfs, logs e diffs):

    ```bash
    poetry run task reset
    ```

2. Baixar as bases de dados especificadas em `data.toml`:

    ```bash
    poetry run task extract
    ```

3. Conferir as bases do PPO e gerar os dados dos volumes em `data/`:

    ```bash
    poetry run task tests
    poetry run task data
    ```

    - Testa: indicadores com data de apuração e sem índice de referência, programas sem ações e se os valores batem entre si (orçamento x programa, programa x ação e ação x localizador).

        - Os avisos ficam em `logs/tests.log` e as divergências ficam em `logs/divergencias_planejamento.csv`.

4. Gerar os volumes em `pdf/`:

    ```bash
    poetry run task v1
    poetry run task v2
    ```

> **Dica**: para executar tudo de uma vez (reset, extract, tests, data, v1 e v2):
>
>    ```bash
>    poetry run task vols
>    ```


## Golden Tests

Esses testes conferem se não houve alterações indesejadas nos arquivos `.tex` e `.pdf` após a geração de novos volumes ou durante refatorações do projeto.

Para ver as diferenças de todos os volumes ou de um volume específico:

```bash
poetry run task diff
poetry run task diff volume1
```

As diferenças ficam em `checks/diff/`:

- `volumeN.diff`: linhas diferentes do `.tex`.

- `volumeN.pdf`: páginas diferentes do `.pdf`, com o que é novo em vermelho e o que saiu em ciano.

Para atualizar os arquivos que serão comparados, localizados em `checks/assets/`, rode:

```bash
poetry run task snapshot
```

> **Dica**: sempre após o envio do PPAG para a Assembleia, salve o `snapshot` gerado, para que ele possa servir de `checkpoint` para a próxima atualização.
