## latex.py

Fica em `utils/python/` e transforma os dados preparados em pdf.

### renderiza

Recebe a pasta do template do volume, o nome do volume e os dados preparados. Na execução, a função:

- procura os templates na pasta do volume (`volumeN/jinja2/`) e em `utils/jinja2/`;

- troca a sintaxe do Jinja pela usada nos templates (ver [templates](#templates));

- remove as linhas em branco que os comandos `\BLOCK{}` deixariam no `.tex`;

- dá erro se o template usar um valor que não foi passado no dicionário;

- preenche o template `volumeN.tex.j2` com os dados, os anos (`utils/anos.txt`) e o ciclo do PPAG (`utils/ppag.txt`).
Devolve o texto do `.tex`.

### compila

Recebe a pasta do template, a pasta `aux_files/` e o nome do volume. Na execução, a função:

- apaga os arquivos auxiliares da execução anterior (`.aux`, `.toc` e `.out`);

- encontra o `pdflatex` do TinyTeX, em `.venv/tinytex/`;

- configura o ambiente do `pdflatex`:

    | Variável | Para quê |
    | --- | --- |
    | `PATH` | usar o `pdflatex` do TinyTeX, mesmo que haja outro LaTeX no computador |
    | `TEXINPUTS` | encontrar arquivos usados pelo `.tex`, como `load_bibliotecas.tex` e `capaPPAG.pdf`, na pasta do volume, em `utils/jinja2/` e em `utils/` |
    | `TEXMFVAR` | guardar o cache do LaTeX dentro do TinyTeX |

- roda o `pdflatex` sobre o `.tex`;

- a saída fica em `aux_files/`, mas o `.pdf` é movido para `pdf/`.

O LaTeX só acerta o sumário e os números de página depois de mais de uma execução, então o `pdflatex` roda de novo até os arquivos auxiliares pararem de mudar. Se não estabilizar em dez execuções, dá erro.

## Templates

Os templates usam o [Jinja](https://jinja.palletsprojects.com/) para gerar LaTeX. Como o LaTeX usa muitas chaves, a sintaxe do Jinja foi trocada:

| Jinja comum | Nos templates | Uso |
| --- | --- | --- |
| `{% ... %}` | `\BLOCK{...}` | comandos, como `for`, `if` e `include` |
| `{{ ... }}` | `\VAR{...}` | valores |
| `{# ... #}` | `\#{...}` | comentários |

Cada volume tem o seu template principal, em `volumeN/jinja2/`. As partes que se repetem nos dois volumes ficam em `utils/jinja2/`:

| Template | O que monta | Dados |
| --- | --- | --- |
| `programa.tex.j2` | quadro do programa | `prepara_programa` |
| `indicadores.tex.j2` | tabela "INDICADOR(ES) DO PROGRAMA" | `prepara_programa` (`indicadores`) |
| `valores.tex.j2` | tabela "VALOR DO PROGRAMA NO ANO" | `prepara_programa` (`valores`) |
| `acao.tex.j2` | quadro da ação e tabela "METAS" | `prepara_acao` |
| `ficha_tecnica.tex.j2` | página "FICHA TÉCNICA" | `ficha_tecnica.txt` |

### volume1.tex.j2

Monta o **Anexo I**. Em ordem, o template monta:

1. a capa (`utils/capaPPAG.pdf`) e o sumário;

2. para cada programa de `programas`:

    - se `nova_area`, uma página com o nome da área;

    - o quadro do programa, a tabela de indicadores e a tabela de valores;

    - para cada UO do programa, as suas ações, com o quadro e a tabela de metas;

3. a ficha técnica.

**Exemplo**

```
Advocacia-Geral                                   ← área temática
├── 043 - DESJUDICIALIZA MINAS                    ← programa
│   └── 1081 - ADVOCACIA GERAL DO ESTADO          ← UO
│       ├── 1010 - FOMENTO À UTILIZAÇÃO DE...     ← ação
│       └── 2030 - CUMPRIMENTO ADMINISTRATIVO...  ← ação
├── 044 - REPRESENTAÇÃO JURÍDICA DO ESTADO...     ← programa
│   └── ...
└── 079 - MODERNIZAÇÃO E APRIMORAMENTO...         ← programa
    └── ...
```

### volume2.tex.j2

Monta o **Anexo II** e o **Anexo III**. Em ordem, o template monta:

1. a capa (`utils/capaPPAG.pdf`) e o sumário;

2. o **Anexo II**, para cada UO de `uos`:

    - se `novo_setor`, uma página com o nome do setor e a lista das suas UOs;

    - o título da UO;

    - para cada programa, o quadro do programa, a tabela de indicadores, a tabela de valores e as ações;

3. o **Anexo III**, com os programas incluídos (`incluidos`), os programas excluídos (`excluidos`) e as ações incluídas ou excluídas de programas existentes (`acoes_programas`);

4. a ficha técnica.

**Exemplo**

```
# ANEXO II
ASSEMBLEIA LEGISLATIVA                           ← setor de governo
├── 1011 - ASSEMBLEIA LEGISLATIVA DO ESTADO...   ← UO
│   ├── 705 - APOIO ÀS POLÍTICAS PÚBLICAS        ← programa
│   │   ├── 7004 - PRECATÓRIOS E SENTENÇAS...    ← ação
│   │   └── 7006 - PROVENTOS DE INATIVOS...      ← ação
│   └── 729 - PROCESSO LEGISLATIVO               ← programa
│       └── 4239 - ELABORAÇÃO LEGISLATIVA...     ← ação
├── 2361 - INSTITUTO DE PREVIDÊNCIA DO...        ← UO
│   └── ...

# ANEXO III
Programas incluídos                                        ← parte
└── 139 - PROGRAMA CAMINHO NAS CHUVAS                      ← programa
    ├── 1071 - GABINETE MILITAR DO GOVERNADOR...           ← UO
    │   └── 4734 - GESTÃO DE RISCOS E DE DESASTRES...      ← ação
    └── 1301 - SECRETARIA DE ESTADO DE INFRAESTRUTURA...   ← UO
        ├── 1036 - CONTENÇÃO DE ENCOSTAS EM ÁREAS...       ← ação
        └── ...
```
