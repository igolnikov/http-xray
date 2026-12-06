# syntax=docker/dockerfile:1
FROM debian:trixie AS build

ARG XRAY_VERSION=v26.11.9

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential git ca-certificates curl unzip && \
    rm -rf /var/lib/apt/lists/*

# 3proxy
RUN git clone --depth 1 https://github.com/3proxy/3proxy.git /tmp/3proxy && \
    cd /tmp/3proxy && \
    make -f Makefile.Linux && \
    cp bin/3proxy /usr/local/bin/3proxy

# Xray: скачиваем, распаковываем, проверяем
RUN mkdir -p /tmp/xray && \
    curl -fsSL -o /tmp/xray.zip \
      "https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip" && \
    unzip -o /tmp/xray.zip -d /tmp/xray && \
    ls -la /tmp/xray && \
    cp /tmp/xray/xray /usr/local/bin/xray && \
    chmod +x /usr/local/bin/xray && \
    /usr/local/bin/xray version

FROM debian:trixie

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    useradd --system --no-create-home --shell /usr/sbin/nologin 3proxy

COPY --from=build /usr/local/bin/3proxy /usr/local/bin/3proxy
COPY --from=build /usr/local/bin/xray /usr/local/bin/xray
COPY start.sh /usr/local/bin/start.sh
COPY 3proxy.cfg /etc/3proxy/3proxy.cfg

RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/xray /usr/local/bin/3proxy

USER root
EXPOSE 3128
ENTRYPOINT ["/usr/local/bin/start.sh"]