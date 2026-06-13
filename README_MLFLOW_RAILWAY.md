# MLflow Server No Railway

Este guia mostra como publicar o MLflow Tracking Server no Railway.

O MLflow Server deve ser criado antes da API.

A API carrega modelos usando:

```text
models:/bitcoin_price_forecaster@homol
```

Ou:

```text
models:/bitcoin_price_forecaster@prod
```

## Papel Do MLflow Server

O MLflow Server guarda:

- experimentos;
- runs;
- métricas;
- artefatos;
- versões de modelo;
- aliases como `homol` e `prod`.

## Por Que Precisa De Volume

Container não é storage permanente.

Se o serviço reiniciar ou for recriado, arquivos locais podem sumir.

Por isso, o MLflow precisa de volume persistente no Railway.

Nesta aula, o volume será montado em:

```text
/mlflow
```

O banco SQLite ficará em:

```text
/mlflow/mlflow.db
```

Os artefatos ficarão em:

```text
/mlflow/artifacts
```

## Arquivo Usado Pelo Railway

No kit local, o Dockerfile está aqui:

```text
railway/mlflow_server/Dockerfile
```

No repo separado `aula-4-mlflow-railway`, ele fica na raiz:

```text
Dockerfile
```

Ele usa `python:3.12-slim` e inicia:

```text
mlflow server
```

O Railway define a variável `PORT` automaticamente.

O Dockerfile usa essa porta no start do servidor.

## Teste Local Opcional

Esta etapa é opcional.

Use apenas se tiver Docker Desktop.

Entre na pasta do serviço.

```powershell
cd railway/mlflow_server
```

Construa a imagem.

```powershell
docker build -t mlflow-aula4 .
```

Rode na porta `5000`.

```powershell
docker run --rm -p 5000:5000 `
  -e PORT=5000 `
  -v "${PWD}\local_mlflow:/mlflow" `
  mlflow-aula4
```

Abra:

```text
http://127.0.0.1:5000
```

Se a porta `5000` estiver ocupada, use a porta `5001`.

```powershell
docker run --rm -p 5001:5001 `
  -e PORT=5001 `
  -v "${PWD}\local_mlflow:/mlflow" `
  mlflow-aula4
```

Abra:

```text
http://127.0.0.1:5001
```

Volte para a raiz da aula.

```powershell
cd ..\..
```

## Criar Serviço No Railway

Acesse:

```text
https://railway.app/dashboard
```

Passos:

1. Clique em **New Project**.
2. Escolha **Deploy from GitHub repo**.
3. Selecione o repositório `aula-4-mlflow-railway`.
4. Crie um serviço para o MLflow.

Como o MLflow tem repo próprio, o `Dockerfile` fica na raiz.

Não configure subpasta como root do serviço.

## Criar Volume

No serviço MLflow:

1. Abra a aba **Volumes**.
2. Clique em **Add Volume**.
3. Configure o mount path:

```text
/mlflow
```

4. Salve.

O volume guarda o banco e os artefatos entre deploys.

## Configurar Variáveis

Abra a aba **Variables**.

Adicione o backend store.

```text
MLFLOW_BACKEND_STORE_URI=sqlite:////mlflow/mlflow.db
```

Adicione o destino dos artefatos.

```text
MLFLOW_ARTIFACTS_DESTINATION=/mlflow/artifacts
```

Não precisa criar `PORT`.

O Railway cria `PORT` automaticamente.

## Criar Domínio

Na aba **Networking**:

1. Clique em **Generate Domain**.
2. Copie a URL gerada.

Ela será usada como:

```text
MLFLOW_TRACKING_URI
```

Exemplo:

```text
https://SEU_MLFLOW.up.railway.app
```

## Registrar Modelos No MLflow Remoto

O servidor remoto começa vazio.

No PowerShell local, aponte o notebook para o MLflow do Railway.

Troque a URL pelo domínio real.

```powershell
$env:MLFLOW_TRACKING_URI="https://SEU_MLFLOW.up.railway.app"
```

Execute o notebook de treino.

```text
01_treinamento_pipeline_bitcoin_mlflow.ipynb
```

Depois execute o notebook de drift e retreino.

```text
05_monitoramento_drift_retreino_promocao.ipynb
```

Isso cria:

- experimento remoto;
- runs remotas;
- modelo `bitcoin_price_forecaster`;
- alias `homol`.

## Conferir No Navegador

Abra a URL do MLflow no navegador.

Procure:

- experimento `aula_4_bitcoin_price_forecasting`;
- runs do treino;
- artifacts;
- modelo `bitcoin_price_forecaster`;
- alias `homol`.

## Usar Na API

Depois de confirmar que o modelo existe no MLflow remoto, configure a API Railway com:

```text
MLFLOW_TRACKING_URI=https://SEU_MLFLOW.up.railway.app
```

E:

```text
MODEL_ALIAS=homol
```

Para produção:

```text
MODEL_ALIAS=prod
```

## Atenção Sobre Segurança

Este setup é didático.

Se o MLflow ficar público, qualquer pessoa com a URL pode tentar acessar a interface.

Para ambiente real, configure autenticação, rede privada, banco gerenciado e política de backup.
