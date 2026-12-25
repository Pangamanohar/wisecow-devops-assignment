FROM ubuntu:22.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       bash cowsay fortune-mod netcat-openbsd ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY wisecow.sh /app/wisecow.sh
RUN chmod 0555 /app/wisecow.sh \
    && useradd --system --uid 10001 --no-create-home wisecow \
    && mkdir -p /tmp \
    && chown 10001:10001 /tmp

USER 10001
EXPOSE 4499
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD bash -c '</dev/tcp/127.0.0.1/4499' || exit 1
CMD ["/app/wisecow.sh"]
