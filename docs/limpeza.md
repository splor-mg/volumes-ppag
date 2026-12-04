Os _outputs_ da geração dos volumes ficam salvos no repositório.

Então, antes de gerar uma nova versão dos volumes, eles devem ser apagados, para não misturar arquivos de versões diferentes.

| Pasta | Conteúdo |
| --- | --- |
| `datapackages/` | bases baixadas pelo `task extract` |
| `data/` | bases tratadas (`*.txt`) |
| `volumeN/pdf/` | arquivos auxiliares do LaTeX (`aux_files/`) |
| `pdf/` | volumes gerados (`*.pdf`) |
| `logs/` | logs das etapas (`*.log`) |

Para apagar esses arquivos:

```bash
task reset
```

Esse comando roda a função `reset` do script `utils/python/utils.py`, que apaga todo o conteúdo, inclusive subpastas, mas mantém as próprias pastas.

As pastas ficam listadas na variável `PASTAS`, no mesmo script.

> **Nota**: no fim, o comando mostra no terminal as pastas que precisaram ser limpas.
