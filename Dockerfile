FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    curl \
    sqlite3 \
    python3 \
    nginx \
    gettext-base \
    git \
    && rm -rf /var/lib/apt/lists/*

# نصب 3x-ui با استفاده از git clone (مطمئن‌ترین روش)
RUN git clone https://github.com/mhsanaei/3x-ui.git /tmp/3x-ui && \
    cd /tmp/3x-ui && \
    bash install.sh -y && \
    cd / && rm -rf /tmp/3x-ui

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /entrypoint.sh
COPY init_inbounds.py /init_inbounds.py

RUN chmod +x /entrypoint.sh /init_inbounds.py

EXPOSE ${PORT}

ENTRYPOINT ["/entrypoint.sh"]
