# Final-Term Section A (Task A1): Custom PostgreSQL database image.
#
# Extends the official postgres:16-alpine image with UTF-8 init defaults,
# an idempotent SQL bootstrap script (enables pgcrypto), and a built-in
# pg_isready healthcheck so the image works identically in Docker Compose
# and Kubernetes.

FROM postgres:16-alpine

LABEL org.opencontainers.image.title="ad-optimizer-db" \
      org.opencontainers.image.description="PostgreSQL 16 database image for Ad Spend Optimization"

ENV POSTGRES_INITDB_ARGS="--encoding=UTF-8 --locale=C.UTF-8"

COPY init/ /docker-entrypoint-initdb.d/

EXPOSE 5432

HEALTHCHECK --interval=10s --timeout=5s --start-period=20s --retries=10 \
    CMD sh -c 'pg_isready -U "${POSTGRES_USER:-adoptimizer}" -d "${POSTGRES_DB:-adoptimizer}"'
