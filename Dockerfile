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

# نصب مستقیم xray-core
RUN mkdir -p /usr/local/x-ui && \
    cd /usr/local/x-ui && \
    curl -Ls https://github.com/mhsanaei/3x-ui/releases/latest/download/x-ui-linux-amd64.tar.gz -o x-ui.tar.gz && \
    tar -xzf x-ui.tar.gz && \
    rm x-ui.tar.gz && \
    chmod +x x-ui

# نصب پنل 3x-ui (نسخه‌ی ثابت و پایدار)
RUN cd /usr/local/x-ui && \
    ./x-ui -y

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /entrypoint.sh
COPY init_inbounds.py /init_inbounds.py

RUN chmod +x /entrypoint.sh /init_inbounds.py

EXPOSE ${PORT}

ENTRYPOINT ["/entrypoint.sh"]
