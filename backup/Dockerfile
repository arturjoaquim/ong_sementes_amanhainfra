FROM alpine:3.20

ARG SUPERCRONIC_VERSION=v0.2.33
ARG SUPERCRONIC_SHA1=71b0d58cc53f6bd72cf2f293e09e294b79c666d8

RUN apk add --no-cache \
      postgresql15-client \
      gzip \
      gnupg \
      bash \
      tzdata \
      ca-certificates \
      curl \
    && curl -fsSLO "https://github.com/aptible/supercronic/releases/download/${SUPERCRONIC_VERSION}/supercronic-linux-amd64" \
    && echo "${SUPERCRONIC_SHA1}  supercronic-linux-amd64" | sha1sum -c - \
    && chmod +x supercronic-linux-amd64 \
    && mv supercronic-linux-amd64 /usr/local/bin/supercronic \
    && apk del curl

ENV TZ=America/Sao_Paulo

# Cria usuario sem privilegios (UID/GID 10001) e diretorio de backups
RUN addgroup -g 10001 -S backupuser \
    && adduser -u 10001 -S -G backupuser backupuser \
    && mkdir -p /backups \
    && chown -R backupuser:backupuser /backups

# Copia configuracoes e scripts com permissoes adequadas
COPY --chown=backupuser:backupuser backup.sh /usr/local/bin/backup.sh
COPY --chown=backupuser:backupuser crontab.txt /etc/crontab

RUN chmod 750 /usr/local/bin/backup.sh \
    && chmod 640 /etc/crontab

USER 10001:10001

HEALTHCHECK --interval=60s --timeout=5s --start-period=10s --retries=3 \
  CMD pgrep supercronic || exit 1

CMD ["/usr/local/bin/supercronic", "/etc/crontab"]
