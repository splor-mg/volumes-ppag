# PPAG

Este projeto tem por finalidade gerar uma versão em pdf dos volumes 1, 2 referentes ao [PLANO PLURIANUAL DE AÇÃO GOVERNAMENTAL - PPAG 2021](http://planejamento.mg.gov.br/planejamento-e-orcamento/plano-plurianual-de-acao-governamental). De forma detalhada, os volumes gerados são:

- Volume I:		Anexo I - Programas e Ações por Área Temática
- Volume II:	Anexo II - Programas e Ãções por Setor de Governo e Anexo III - Programas e Ações Incluídos e Excluídos


- Volume III: Programas e Ações por Eixos

### Requerimentos

Ver a seção de Requerimentos do projeto da LOA. Arquivo presente em [.../LOA/wiki/Requerimentos.md](https://bitbucket.org/danielns/loa/src/c2b445604fbf9738eed6a4cf6c583405e0bffd4a/wiki/Requerimentos.md)

### Inicialização do Projeto

Os passos para inicialização de um novo projeto são:

1. Executar o container Docker com o comando `make docker` no git bash.

2. Atualizar as bases de dados no diretório `bancos/`;
    - acoes_planejamento.txt 
    - BASE_QDD_FISCAL.xls
    - BASE_QDD_INVESTIMENTO.xls
    - BASE_QDD_PLURIANUAL.xls
    - BASE_QDD_PLURIANUAL_INVEST.xls
    - indicadores_planejamento.txt 
    - localizadores_Todos_planejamento.txt 
    - programas_planejamento.txt 

Para realizar a atualização basta atualizar o arquivo data.yaml com os datapackages necessários e executar o comando `dpm install` na linha de comando do docker.

1. Alterar as páginas de título nos arquivos `Rnw/1.volume1.Rnw`, `Rnw/2.volume1.Rnw` e `Rnw/3.volume1.Rnw` de modo a considerar a nova data de vigência do PPAG;

2. Converter os bancos `.xls` para `.xlsx` e tratar caracteres especiais possivelmente presentes nos arquivos **.txt**: 

    ```
    make format
    ```

3. Demandar a atualização dos seguintes arquivos:
    - `bancos/!PERMANENTE_ficha_tecnica.xlsx`: para todos os volumes; 
    - `config/funcoes.R` função `is_outros_poderes(base)`: para o volume 2

4. Atualizar todos os arquivos `data/*.csv` e gerar os arquivos dos volumes pdf. Esse passo será realizado a partir do seguinte comando make

    ```
    make volumes
    ```

    Também é possível gerar os volumes separadamente, com o comandos `make v1` e `make v2`.

5. Verificar a pasta `logs/` em busca de erros esperados na execução dos scripts.

	Se for necessário informação sobre qual script estava sendo executado para rastrear algum erro durante a geração dos volumes defina a variável de ambiente `VERBOSE="--verbose"` no arquivo `.env` e gere o volume novamente.

### Testes

1. `test_qdd_programa_planejamento(...)`:
	- **Objetivo:** Compara os valores totais por programa para os anos 2017, 2018, 2019 e 2020 entre os bancos qdd_total (junção entre BASE_QDD, BASE_QDD_PLURIANUAL, BASE_QDD_PLURIANUAL_INVEST, BASE_QDD_INVESTIMENTO) e programa_planejamento.txt
	- **Resultado:** Ao encontrar diferenças gera o arquivo `logs/teste_V3_QDD_programas_planejamentos.csv`
	- **Observação:** Teste demandado pela DCGF. Reportar em caso de divergencias 

2. `test_acoes_localizadores(...)`:
	- **Objetivo:** Compara os valores totais por AÇÃO e UO para os anos 2017, 2018, 2019 e 2020 entre os bancos `acoes_planejamento.txt` e `localizadores_planejamento.txt`
	- **Resultado:** Ao encontrar diferenças gera o arquivo `logs/testeV3_ACAO_LOCALIZADORES.csv`
	- **Observação:** Teste não demandado pela DCGF. Valores presentes no banco `acoes_planejamento.txt` não são utilizados na confecção dos volumes.

