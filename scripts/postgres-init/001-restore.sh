#!/bin/sh
set -eu

: "${ENGINE_CORE_DB_PASSWORD:?Start the stack with ruby scripts/engine-compose.rb up}"
: "${ENGINE_CHAT_DB_PASSWORD:?Start the stack with ruby scripts/engine-compose.rb up}"
: "${ENGINE_AUX_DB_PASSWORD:?Start the stack with ruby scripts/engine-compose.rb up}"

psql --username "$POSTGRES_USER" --dbname postgres --set ON_ERROR_STOP=1 <<'SQL'
\getenv core_password ENGINE_CORE_DB_PASSWORD
\getenv chat_password ENGINE_CHAT_DB_PASSWORD
\getenv aux_password ENGINE_AUX_DB_PASSWORD
CREATE ROLE commerce LOGIN PASSWORD :'core_password';
CREATE ROLE commerce_chat LOGIN PASSWORD :'chat_password';
CREATE ROLE commerce_auxiliary LOGIN PASSWORD :'aux_password';

CREATE DATABASE commerce OWNER commerce;
CREATE DATABASE commerce_chat OWNER commerce_chat;
CREATE DATABASE commerce_auxiliary OWNER commerce_auxiliary;
SQL

# Run the baseline as the application role so it owns the restored objects.
# The dump creates the public schema itself.
PGOPTIONS='-c role=commerce' psql --username "$POSTGRES_USER" --dbname commerce \
    --set ON_ERROR_STOP=1 --single-transaction \
    --command 'DROP SCHEMA public' \
    --file /backup/backup-pathao-enterprise-local-latest.sql \
    --command 'SET search_path TO public' \
    --file /backup/products_is_draft.sql

psql --username "$POSTGRES_USER" --dbname commerce --set ON_ERROR_STOP=1 <<'SQL'
CREATE EXTENSION IF NOT EXISTS pg_cron;
SQL

PGOPTIONS='-c role=commerce_chat' psql --username "$POSTGRES_USER" --dbname commerce_chat \
    --set ON_ERROR_STOP=1 --single-transaction --file /backup/init_chat.sql
PGOPTIONS='-c role=commerce_auxiliary' psql --username "$POSTGRES_USER" --dbname commerce_auxiliary \
    --set ON_ERROR_STOP=1 --single-transaction --file /backup/init_aux.sql
