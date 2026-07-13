#!/usr/bin/env bash

set -euo pipefail

DB_NAME="${1:-library_system}"
DB_USER="${2:-library_app}"
DB_PASSWORD="${3:-LibraryApp_2026}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SQL_FILE="${PROJECT_ROOT}/library_opengauss.sql"
MIGRATION_DIR="${PROJECT_ROOT}/src/main/resources/sql"
MIGRATION_FILE="${MIGRATION_DIR}/migration_v2.sql"
GSQL_BIN="/usr/opengauss/bin/gsql"
GAUSS_ENV="LD_LIBRARY_PATH=/usr/opengauss/lib:\$LD_LIBRARY_PATH"
GSQL_CMD="sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN}"
TMP_SQL="/tmp/library_opengauss.sql"
TMP_MIGRATION_DIR="/tmp/librarysystem_sql"
TMP_MIGRATION="${TMP_MIGRATION_DIR}/migration_v2.sql"

if [[ ! -f "${SQL_FILE}" ]]; then
  echo "openGauss init script not found: ${SQL_FILE}" >&2
  exit 1
fi

if [[ ! -f "${MIGRATION_FILE}" ]]; then
  echo "openGauss migration script not found: ${MIGRATION_FILE}" >&2
  exit 1
fi

cp "${SQL_FILE}" "${TMP_SQL}"
chmod 644 "${TMP_SQL}"

# 把迁移脚本目录复制到 /tmp，避免 su opengauss 时无法访问 /root/...
rm -rf "${TMP_MIGRATION_DIR}"
mkdir -p "${TMP_MIGRATION_DIR}"
cp "${MIGRATION_DIR}"/*.sql "${TMP_MIGRATION_DIR}/"
chmod 644 "${TMP_MIGRATION_DIR}"/*.sql

ROLE_SQL="$(mktemp)"
GRANT_SQL="$(mktemp)"
trap 'rm -f "${ROLE_SQL}" "${GRANT_SQL}" "${TMP_SQL}"; rm -rf "${TMP_MIGRATION_DIR}"' EXIT
chmod 644 "${ROLE_SQL}" "${GRANT_SQL}"

cat > "${ROLE_SQL}" <<SQL
DO \$\$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${DB_USER}') THEN
        EXECUTE format('CREATE USER %I WITH PASSWORD %L', '${DB_USER}', '${DB_PASSWORD}');
    END IF;
END
\$\$;
SQL

cat > "${GRANT_SQL}" <<SQL
GRANT CONNECT ON DATABASE ${DB_NAME} TO ${DB_USER};
GRANT USAGE ON SCHEMA public TO ${DB_USER};
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO ${DB_USER};
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO ${DB_USER};
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ${DB_USER};
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO ${DB_USER};
SQL

sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN} -p 7654 -d postgres -U opengauss -f "${ROLE_SQL}"

if ! sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN} -p 7654 -d postgres -U opengauss -Atqc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'" | grep -qx '1'; then
  sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN} -p 7654 -d postgres -U opengauss -c "CREATE DATABASE ${DB_NAME};"
fi

sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN} -p 7654 -d ${DB_NAME} -U opengauss -f "${TMP_SQL}"

# 迁移脚本内部用 \i 引用了同目录下的其他 .sql 文件，必须在 /tmp 副本目录执行。
(
  cd "${TMP_MIGRATION_DIR}"
  sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN} -p 7654 -d ${DB_NAME} -U opengauss -f "${TMP_MIGRATION}"
)

sudo -u opengauss ${GAUSS_ENV} ${GSQL_BIN} -p 7654 -d ${DB_NAME} -U opengauss -f "${GRANT_SQL}"

echo "openGauss database initialized with v2 migration: ${DB_NAME}"
