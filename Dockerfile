FROM python:3.11-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VENV_PATH=/opt/venv

WORKDIR /build

RUN python -m venv "$VENV_PATH"
ENV PATH="$VENV_PATH/bin:$PATH"

COPY pyproject.toml ./

# Extract runtime dependencies from pyproject.toml and install them into the virtualenv.
RUN python - <<'PY'
import tomllib
from pathlib import Path

pyproject = tomllib.loads(Path('pyproject.toml').read_text(encoding='utf-8'))
deps = pyproject['project']['dependencies']
Path('/tmp/requirements.txt').write_text('\n'.join(deps) + '\n', encoding='utf-8')
print('Resolved dependencies:', len(deps))
PY

RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r /tmp/requirements.txt


FROM python:3.11-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VENV_PATH=/opt/venv \
    PATH=/opt/venv/bin:$PATH \
    ENV_TYPE=production

WORKDIR /app

RUN addgroup --system app \
    && adduser --system --ingroup app app

COPY --from=builder /opt/venv /opt/venv
COPY app ./app
COPY pyproject.toml ./
COPY Procfile ./

EXPOSE 8080

USER app

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
