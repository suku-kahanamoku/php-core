#!/bin/bash
# Provision a new, empty host only. Existing data and credentials must survive upgrades.
set -euo pipefail
umask 077
root=/opt/php-core
mkdir -m 700 "$root"
cd "$root"
mkdir -m 700 secrets backups
install -d -o 999 -g 999 -m 700 mysql secrets/mysql
install -d -o 33 -g 33 -m 700 files temp

openssl rand -hex 32 > secrets/mysql/root-password
openssl rand -hex 32 > secrets/mysql/db-password
chown 999:999 secrets/mysql/*-password
printf '[client]\nuser=root\npassword=%s\n' "$(cat secrets/mysql/root-password)" > secrets/mysql/root.cnf

printf 'INTERNAL_API_KEY=%s\n' "$(openssl rand -hex 32)" > secrets/frontend.env
{
    cat secrets/frontend.env
    printf 'DB_PASSWORD=%s\n' "$(cat secrets/mysql/db-password)"
    cat <<'ENV'
APP_ENV=production
APP_URL=http://127.0.0.1:18088
DB_HOST=db
DB_NAME=php_core
DB_USER=php_core
FRANCHISE_CODES=zajeci.localhost:zajeci,vinozezajeci.localhost:zajeci,vinozezajeci.cz:zajeci,zoo.localhost:zoo,zoo-crm.netlify.app:zoo,fun.localhost:fun,fann.localhost:fann,fann-crm.netlify.app:fann,etymolog.localhost:etymolog,etymolog.prasentace.cz:etymolog,tram.localhost:tram,sry.localhost:sry,api.sorry-jako.eu:sry,app.sorry-jako.eu:sry,collegas.localhost:collegas,collegas.cz:collegas,collegas.netlify.app:collegas,prasentace.localhost:prasentace,prasentace.cz:prasentace,prasentace.netlify.app:prasentace,elevateweb-studio.com:elevateweb-studio
MAILER_FROM=no-reply@example.com
MAILER_FROM_NAME=php-core
MAILER_SMTP_HOST=mailpit
MAILER_SMTP_PORT=1025
MAILER_SMTP_AUTH=false
MAILER_SMTP_SECURE=none
ENV
} > secrets/api.env
chown root:33 secrets/api.env
chmod 640 secrets/api.env
