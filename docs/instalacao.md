## Requisitos

É preciso ter instalados o Python 3.11 ou mais recente e o gerenciador de dependências [Poetry](https://python-poetry.org/).

## Poetry

Primeiro, configure o Poetry para criar o ambiente virtual dentro do projeto, na pasta `.venv/`:

```bash
poetry config virtualenvs.in-project true
```

Depois, instale as dependências. O Poetry cria o ambiente virtual automaticamente:

```bash
poetry install
```

Por fim, ative o ambiente virtual:

```bash
source .venv/bin/activate
```

## LaTeX

Com o ambiente virtual ativado, instale o LaTeX:

```bash
task latex
```

Esse comando roda a função `latex` do script `utils/python/utils.py`, que baixa:

- o **TinyTeX**, uma distribuição pequena do LaTeX, por meio do pacote Python **pytinytex**;

- os **pacotes extras do LaTeX**, por meio do gerenciador de pacotes do TinyTeX, o **tlmgr**.

Tudo é instalado no ambiente virtual, em `.venv/tinytex/`.

A versão do TinyTeX, a data do CTAN e os pacotes extras precisam ser especificados em `utils/python/utils.py`, nas variáveis:

- `VERSAO_TINYTEX`: versão do TinyTeX;

- `CTAN`: endereço do repositório de onde vêm os pacotes, fixado numa data, para que os pacotes tenham sempre a mesma versão;

- `PACOTES`: lista dos pacotes extras.
