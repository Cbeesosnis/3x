FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    curl \
    sqlite3 \
    python3 \
    nginx \
    gettext-base \
    && rm -rf /var/lib/apt/lists/*

# نصب 3x-ui با استفاده از bash به جای sh
RUN curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh | bash -s - -y

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /entrypoint.sh
COPY init_inbounds.py /init_inbounds.py

RUN chmod +x /entrypoint.sh /init_inbounds.py

EXPOSE ${PORT}

ENTRYPOINT ["/entrypoint.sh"]
