# Versão inicial funcional para medir o antes: maior que 150 MB.
FROM python:3.12-slim AS antes
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ ./app/
COPY static/ ./static/
RUN useradd --system --uid 10001 loja && chown -R loja:loja /app
USER loja
EXPOSE 8000
CMD ["uvicorn", "app:api", "--host", "0.0.0.0", "--port", "8000"]

# Dependências compiladas/instaladas em estágio separado usando wheels Alpine.
FROM python:3.12-alpine AS dependencias
WORKDIR /tmp
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# Imagem final: Alpine + apenas dependências de runtime e código da aplicação.
FROM python:3.12-alpine AS final
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY --from=dependencias /install /usr/local
COPY app/ ./app/
COPY static/ ./static/
RUN addgroup -S loja && adduser -S -G loja loja && chown -R loja:loja /app
USER loja
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2)"]
CMD ["uvicorn", "app:api", "--host", "0.0.0.0", "--port", "8000"]
