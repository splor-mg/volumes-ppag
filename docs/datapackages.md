## Bases brutas em datapackages/

As bases são baixadas com o [dpm](https://github.com/splor-mg/dpm), a partir dos datapackages e recursos listados no arquivo `data.toml`.

Neste arquivo, durante a elaboração do PPAG, altere o "path" de cada datapackage, substituindo o hash do commit por `main`, para usar sempre a versão mais recente.

> **Observação**: quando a versão final estiver pronta, volte a colocar o commit com a versão das bases que deve ser usada.

Com o ambiente virtual ativado, atualize a pasta `datapackages/`:

```bash
dpm install

# ou a tarefa
task extract
```

### apoio

As bases de apoio vêm do repositório [dados-volumes-loa](https://github.com/splor-mg/dados-volumes-loa).

A DCPPN atualiza manualmente esses arquivos em Excel, armazenados no SharePoint.

O script do dados-volumes-loa exporta esses arquivos para a pasta `data-raw/`.

> **Observação**: não se esqueça de atualizar o `datapackage.yaml` desse repositório com o caminho correto do SharePoint.

Para o PPAG, só é necessário o recurso `ficha_tecnica`.

### ppo

As bases do PPO vêm de um repositório diferente a cada ano: [dados-ppo](https://github.com/orgs/splor-mg/repositories?q=dados-ppo). Esse repositório guarda apenas os dados e os metadados.

Ele é atualizado automaticamente durante setembro. Fora desse período, pode ser atualizado manualmente pelo workflow [etl](https://github.com/splor-mg/dados-orcamentarios/actions/workflows/etl.yaml) do repositório [dados-orcamentarios](https://github.com/splor-mg/dados-orcamentarios).

Não se esqueça de atualizar o ano do repositório no arquivo `data.toml`.

Para o PPAG, são necessários os recursos:

- `orcamento_despesa`

- `orcamento_despesa_investimento`

- `planejamento_acao`

- `planejamento_indicador`

- `planejamento_localizador`

- `planejamento_programa`


## Configurações em utils/

### ano

Atualize os quatro anos de previsão dos valores no arquivo `utils/anos.txt`, separados por espaço:

```
ano0 ano1 ano2 ano3
```

### ppag

Atualize os anos do ciclo do PPAG no arquivo `utils/ppag.txt`, separados por hífen:

```
ano_inicio-ano_fim
```

### capa

Atualize as capas do exercício atual no arquivo `utils/capaPPAG.pdf`.

> **Observação**: deve ser um único arquivo com todas as capas na ordem correta.
