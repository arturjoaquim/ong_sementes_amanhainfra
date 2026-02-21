FROM alpine:3.20

RUN apk add --no-cache \
      postgresql15-client \
      gzip \
      gnupg \
      busybox-suid \
      bash \
      tzdata \
      ca-certificates

ENV TZ=America/Sao_Paulo

# Copia configuracoes e scripts
COPY backup.sh /usr/local/bin/backup.sh
COPY crontab.txt /etc/crontabs/root

RUN chmod +x /usr/local/bin/backup.sh

CMD ["crond", "-f", "-l", "2"]
