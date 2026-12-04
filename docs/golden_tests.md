Esses testes conferem se houve alterações nos arquivos `.tex` e `.pdf` após a geração de novos volumes ou durante refatorações do projeto.

A versão de referência deve estar salva em `checks/assets/`.

## Comparação dos volumes

Depois de [gerar os volumes](volumes/dados.md), compare-os com a versão de referência:

```bash
# todos os volumes
task diff

# volume específico
task diff volume1
```

Esse comando roda a função `diff` do script `checks/utils.py`, que compara, para cada volume:

| Arquivo gerado | Referência |
| --- | --- |
| `volumeN/pdf/aux_files/volumeN.tex` | `checks/assets/tex/volumeN.tex` |
| `pdf/volumeN.pdf` | `checks/assets/pdf/volumeN.pdf` |

Se algum volume tiver diferenças, o log ficará disponível em `checks/diff/`. Esta pasta é apagada e criada de novo a cada execução, então só guarda o resultado da última comparação.

### .tex

A função `compara_tex()`, do script `checks/utils.py`, compara os dois `.tex` linha a linha, ignorando espaços, e mostra cada trecho alterado em `checks/diff/volumeN.diff`.

```diff
@@ linha 120 (antes) / 120 (agora) @@
  \VAR{...}
- linha como estava na referência
+ linha como está agora
  \VAR{...}
```

### .pdf

A função `compara_pdf()`, do script `checks/utils.py`:

- encontra, para cada página da referência, a correspondente na versão nova, ignorando as que só mudaram de posição;

- compara cada par de páginas pixel a pixel;

- sobrepõe as páginas que mudaram e salva em `checks/diff/volumeN.pdf`: em **preto** fica o que não mudou, em **vermelho** o que entrou e em **ciano** o que saiu, com uma barra vermelha na margem marcando as linhas alteradas;

- avisa no terminal se o número de páginas mudou.

## Atualização da referência

Quando as diferenças estiverem conferidas e corretas, atualize a referência com os volumes gerados:

```bash
# todos os volumes
task snapshot

# volume específico
task snapshot volume1
```

Esse comando roda a função `snapshot` do script `checks/utils.py`, que copia o `.tex` e o `.pdf` de cada volume para `checks/assets/`.

!!! tip "Dica"

    Sempre que o PPAG for enviado para a Assembleia, rode `task snapshot` e salve a referência no repositório.
    Assim, a versão enviada serve de ponto de partida para a próxima atualização.
