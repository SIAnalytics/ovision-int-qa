FROM mcr.microsoft.com/playwright/python:v1.47.0-noble

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    POETRY_VIRTUALENVS_IN_PROJECT=true
WORKDIR /app

# 기본 이미지에 포함된 Chromium 129와 별도로 108을 설치한다.
RUN apt-get update && apt-get install -y --no-install-recommends unzip python3-venv \
    && rm -rf /var/lib/apt/lists/*
COPY scripts/install_chromium_108.sh scripts/
RUN bash scripts/install_chromium_108.sh

RUN python -m venv /opt/poetry \
    && /opt/poetry/bin/pip install --no-cache-dir poetry==2.2.1
COPY pyproject.toml poetry.lock ./
RUN /opt/poetry/bin/poetry install --no-root --no-interaction --no-ansi \
    && chown pwuser:pwuser /app

COPY . .
USER 1001:1001
ENTRYPOINT ["/app/.venv/bin/python", "-m", "pytest"]
CMD ["-v", "--chromium-version=both"]
