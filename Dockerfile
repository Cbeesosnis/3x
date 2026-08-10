FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# نصب پیش‌نیازها
RUN apt-get update && apt-get install -y \
    curl \
    sqlite3 \
    python3 \
    nginx \
    gettext-base \
    && rm -rf /var/lib/apt/lists/*

# نصب جدیدترین نسخه پنل سنایی (MHSanaei) به صورت خودکار با پاسخ Yes
RUN bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh) -y

# کپی فایل‌های تنظیمات
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /entrypoint.sh
COPY init_inbounds.py /init_inbounds.py

# اجرایی کردن اسکریپت‌ها
RUN chmod +x /entrypoint.sh /init_inbounds.py

# پورتی که Railway به ما می‌دهد
EXPOSE ${PORT}

# نقطه ورود
ENTRYPOINT ["/entrypoint.sh"]