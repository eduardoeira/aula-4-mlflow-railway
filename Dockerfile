FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV MLFLOW_BACKEND_STORE_URI=sqlite:////mlflow/mlflow.db
ENV MLFLOW_ARTIFACTS_DESTINATION=/mlflow/artifacts

RUN pip install --no-cache-dir --upgrade pip             && pip install --no-cache-dir mlflow

RUN mkdir -p /mlflow/artifacts

CMD ["sh", "-c", "exec mlflow server --host 0.0.0.0 --port ${PORT:-5000} --backend-store-uri ${MLFLOW_BACKEND_STORE_URI} --artifacts-destination ${MLFLOW_ARTIFACTS_DESTINATION}"]
