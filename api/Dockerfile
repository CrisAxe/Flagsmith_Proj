# Stage 1: install the dependencies
FROM python:3.13-slim-bookworm AS build
# uv installs the Python packages
COPY --from=ghcr.io/astral-sh/uv:0.14.0 /uv /bin/uv
ENV UV_PROJECT_ENVIRONMENT=/opt/venv UV_PYTHON_DOWNLOADS=never UV_LINK_MODE=copy
WORKDIR /app
# Dependency lists first, so Docker can reuse this layer
COPY api/pyproject.toml api/uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

# Stage 2: the final image
FROM python:3.13-slim-bookworm
ENV PATH=/opt/venv/bin:$PATH \
    DJANGO_SETTINGS_MODULE=app.settings.production \
    PROMETHEUS_MULTIPROC_DIR=/tmp/prometheus \
    ACCESS_LOG_LOCATION=/dev/null \
    PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
# Take only the installed packages from stage 1
COPY --from=build /opt/venv /opt/venv
COPY api/ ./
COPY .release-please-manifest.json ./.versions.json
# Gather the static files and create a temporary folder
RUN python manage.py collectstatic --no-input \
    && mkdir -p /tmp/prometheus && chmod 1777 /tmp/prometheus
# Run as the unprivileged "nobody" user
USER 65534
EXPOSE 8000
ENTRYPOINT ["flagsmith"]
# Start the server only; migrations run separately
CMD ["serve"]