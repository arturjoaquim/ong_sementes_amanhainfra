#!/bin/bash
set -e

DATA=$(date '+%Y-%m-%d_%H-%M')
ARQUIVO="/backups/backup_$DATA.sql.gz"
ARQUIVO_GPG="$ARQUIVO.gpg"
TMP="/backups/tmp.sql"

echo "Iniciando backup em $DATA"

# 1. Dump lógico completo
PGPASSWORD="$POSTGRES_PASSWORD" \
  pg_dumpall -h "$POSTGRES_HOST" -U "$POSTGRES_USER" > "$TMP"

# 2. Compacta
gzip "$TMP"
mv "$TMP.gz" "$ARQUIVO"

# 3. Criptografa o backup com senha GPG simétrica
gpg --batch --yes -c \
    --passphrase "$GPG_PASS" \
    "$ARQUIVO"

# 4. Remove o arquivo sem criptografia
rm "$ARQUIVO"

echo "Backup finalizado: $ARQUIVO_GPG"
