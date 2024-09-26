# PPAG

Este projeto tem por finalidade gerar uma versão em pdf dos volumes 1, 2 referentes ao [PLANO PLURIANUAL DE AÇÃO GOVERNAMENTAL - PPAG 2021](http://planejamento.mg.gov.br/planejamento-e-orcamento/plano-plurianual-de-acao-governamental). De forma detalhada, os volumes gerados são:

- Volume I:		Anexo I - Programas e Ações por Área Temática
- Volume II:	Anexo II - Programas e Ãções por Setor de Governo e Anexo III - Programas e Ações Incluídos e Excluídos

Nota: Os arquivos utilizados para geração do volume I e II são referidos no código do projeto em vários momentos como `3.volume3` e  `2.volume_geral` respectivamente. Em futuras iterações é necessária uma refatoração de todo o código do projeto para ajustar essas diferenças.

### Requerimentos

É necessário ter o [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado e configurado e a imagem do container do projeto baixada, atualmente disponível em https://hub.docker.com/r/fjuniorr/volumes .

Nota: É necessário possuir permissão, usuário e senha, para obter a imagem do container no docker hub.

### Inicialização do Projeto

1. Demandar a atualização das bases de dados utilizadas no projeto e garantir que seus respectivos datapackages, `dados-sigplan` e `dados-sisor`, do ano corrente sejam devidamente atualizados no Git:
   - acoes_planejamento.txt
   - BASE_QDD_FISCAL.xls
   - BASE_QDD_INVESTIMENTO.xls
   - BASE_QDD_PLURIANUAL.xls
   - BASE_QDD_PLURIANUAL_INVEST.xls
   - indicadores_planejamento.txt
   - localizadores_Todos_planejamento.txt
   - programas_planejamento.txt


2. Demandar a atualização dos seguintes arquivos:
    - `bancos/!PERMANENTE_ficha_tecnica.xlsx`: para todos os volumes; 
    - `config/funcoes.R` função `is_outros_poderes(base)`: para o volume 2


3. Atualizar os nomes das colunas para o ciclo atual do ppag nas funções `load_programas`, `load_acoes`, `load_localizadores`, `load_indicadores`, no arquivo `config/helper_ler_bancos.R`. Ex.:
```R
load_programas = function(base) {
	[...]
	`Previsão Orçamentária 2024`                              = readr::col_double(),
	`Previsão Orçamentária 2025`                              = readr::col_double(),
	`Previsão Orçamentária 2026`                              = readr::col_double(),
	`Previsão Orçamentária 2027`                              = readr::col_double(),
	[...]
```

4. Atualizar da mesma forma que o item anterior a função `ler_indicadores_planejamento` no arquivo `config/ler_bancos/ler_indicadores_planejamento.R`:

```R
ler_indicadores_planejamento = function(caminho){
    [...]
    nomes_esperados = c("codigo.do.programa", 
                        "nome.do.programa", 
                        "exclusao.logica.do.programa", 
                        "indicador", 
                        "exclusao.logica.do.indicador", 
                        "unidade.de.medida", 
                        "indice.de.referencia", 
                        "em.apuracao...2024.", 
                        "data.de.apuracao", 
                        varsValores)
    [...]
```

### Geração dos pdfs

Essas etapas devem ser realizadas com a imagem docker atualizada e o Docker Desktop em execução.

1. Atualizar a imagem do container docker para a versão mais atual:
```
docker pull fjuniorr/volumes:ploa2025
```

sendo `ploa2025` o nome da imagem. Esse deve ser substituído pela nome adequado a cada execução do projeto.

1. Crie um container para geração dos PDFs:
```
make docker
```

1. Faça download das dependências de dados especificadas em data.yaml:
```
dpm install
```

1. Converter os bancos .xls para .xlsx, tratar caracteres especiais possivelmente presentes nos arquivos .txt e mover as bases de dados baixadas pelo `dpm install` para a pasta bancos:
```
make format
```

1. Remover todos os bancos .txt da pasta `data/` ou dos arquivos de log da pasta `logs/` remanescentes da geração dos volumes do ano anterior. Isso evitará a manutenção de arquivos para UO's que não existem mais e excluirá mensagens de log não atuais. Os comandos para remover todos os arquivos de cada pasta são:
```
make rm dir=data
make rm dir=logs
```

1. Atualizar todos os bancos .txt e gerar os arquivos dos volumes .pdf. Esse passo pode ser realizado pelos comandos make. Sugere-se montar volume por volume, do mais fácil para o mais dificil segundo a orgem abaixo:
```
make v1
make v2
```

1. Verificar a pasta `logs/` em busca de erros esperados na execução dos scripts.

    Se for necessário informação sobre qual script estava sendo executado para rastrear algum erro durante a geração dos volumes defina a variável de ambiente `VERBOSE="--verbose"` no arquivo `.env` e gere o volume novamente.

## Golden Tests
Esses testes são utilizados para conferência que não houve introdução de alterações não desejadas nos arquivos .tex e pdf após a geração de novos volumes ou durante refatorações do projeto.

A estratégia consiste em armazenar nas pastas `checks/assets/` versões validadas dos arquivos (golden master), e, depois da geração de novos volumes, comparar se houve alguma alteração nos arquivos. Se houve apenas alterações esperadas, os arquivos armazenados em checks/assets/ devem ser atualizados.

### Exemplos
Para realizar todas as conferências execute

```
make check
```

A avaliação das diferenças é feita para cada volume. Caso não exista diferença o output vai ser simplesmente:
```
python3 checks/utils.py diff 2.volume_geral

Results:..
```

```
python3 checks/utils.py diff 3.volume3

Results:..
```

Nota: importante rodar o comando acima com python3, versões 2.x do Python não aceitam padrões utilizados nos testes deste projeto.

### Testes (Legados)

1. `test_qdd_programa_planejamento(...)`:
	- **Objetivo:** Compara os valores totais por programa para os anos 2017, 2018, 2019 e 2020 entre os bancos qdd_total (junção entre BASE_QDD, BASE_QDD_PLURIANUAL, BASE_QDD_PLURIANUAL_INVEST, BASE_QDD_INVESTIMENTO) e programa_planejamento.txt
	- **Resultado:** Ao encontrar diferenças gera o arquivo `logs/teste_V3_QDD_programas_planejamentos.csv`
	- **Observação:** Teste demandado pela DCGF. Reportar em caso de divergencias 

2. `test_acoes_localizadores(...)`:
	- **Objetivo:** Compara os valores totais por AÇÃO e UO para os anos 2017, 2018, 2019 e 2020 entre os bancos `acoes_planejamento.txt` e `localizadores_planejamento.txt`
	- **Resultado:** Ao encontrar diferenças gera o arquivo `logs/testeV3_ACAO_LOCALIZADORES.csv`
	- **Observação:** Teste não demandado pela DCGF. Valores presentes no banco `acoes_planejamento.txt` não são utilizados na confecção dos volumes.

