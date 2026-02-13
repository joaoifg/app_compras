# Multi-stage build para otimizar tamanho da imagem final
FROM python:3.11-slim as builder

WORKDIR /app

# Install system dependencies necessárias para compilar pacotes Python
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    g++ \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Criar virtual environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Instalar dependências Python
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Stage final - imagem mínima
FROM python:3.11-slim

WORKDIR /app

# Copiar apenas o virtual environment do builder
COPY --from=builder /opt/venv /opt/venv

# Instalar apenas runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Usar o virtual environment
ENV PATH="/opt/venv/bin:$PATH"

# Criar usuário não-root para segurança
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app
USER appuser

# Copiar código da aplicação
COPY --chown=appuser:appuser . .

# Expose port
EXPOSE 8000

# Health check (usando curl via python ou wget)
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Run the application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
