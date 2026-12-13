#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-or-later
# Runs once on first database initialisation. The owner role runs migrations;
# the application role only gets data privileges, narrowed further by migrations.
set -eu

APP_PW_ESCAPED=$(printf '%s' "$POSTGRES_APP_PASSWORD" | sed "s/'/''/g")
OWNER_PW_ESCAPED=$(printf '%s' "$POSTGRES_OWNER_PASSWORD" | sed "s/'/''/g")

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
CREATE ROLE ${POSTGRES_APP_USER} LOGIN PASSWORD '${APP_PW_ESCAPED}';
CREATE ROLE ${POSTGRES_OWNER_USER} LOGIN CREATEDB PASSWORD '${OWNER_PW_ESCAPED}';
-- Lets the owner (migrations, tests) act as the application role with SET ROLE.
GRANT ${POSTGRES_APP_USER} TO ${POSTGRES_OWNER_USER};
ALTER DATABASE ${POSTGRES_DB} OWNER TO ${POSTGRES_OWNER_USER};
GRANT CONNECT ON DATABASE ${POSTGRES_DB} TO ${POSTGRES_APP_USER};
GRANT USAGE ON SCHEMA public TO ${POSTGRES_APP_USER};
SQL

/opt/poresira/apply-default-privileges.sh
