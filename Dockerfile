FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    curl \
    sqlite3 \
    python3 \
    nginx \
    gettext-base \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# دانلود، استخراج و نصب 3x-ui با مسیردهی صحیح
RUN mkdir -p /usr/local/x-ui && \
    cd /usr/local/x-ui && \
    curl -Ls https://github.com/mhsanaei/3x-ui/releases/latest/download/x-ui-linux-amd64.tar.gz -o x-ui.tar.gz && \
    tar -xzf x-ui.tar.gz && \
    rm x-ui.tar.gz && \
    chmod +x x-ui/x-ui x-ui/bin/xray-linux-* x-ui/x-ui.sh && \
    cp x-ui/x-ui.sh /usr/bin/x-ui && \
    ./x-ui/x-ui -y

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /entrypoint.sh
COPY init_inbounds.py /init_inbounds.py

RUN chmod +x /entrypoint.sh /init_inbounds.py

EXPOSE ${PORT}

ENTRYPOINT ["/entrypoint.sh"]
