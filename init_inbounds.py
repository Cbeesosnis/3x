import sqlite3
import json
import os
import time

DB_PATH = '/etc/x-ui/x-ui.db'

def wait_for_db():
    print("⏳ Waiting for database file...")
    while not os.path.exists(DB_PATH):
        time.sleep(1)
    print("✅ Database found!")

def add_inbound(cursor, user_id, port, remark, path):
    # بررسی تکراری نبودن پورت
    cursor.execute("SELECT id FROM inbounds WHERE port = ?", (port,))
    if cursor.fetchone():
        print(f"⚠️ Inbound with port {port} already exists. Skipping.")
        return

    settings = json.dumps({
        "clients": [],
        "decryption": "none"
    })

    stream_settings = json.dumps({
        "network": "ws",
        "security": "none",
        "wsSettings": {
            "path": path,
            "headers": {}
        }
    })

    sniffing = json.dumps({"enabled": False})
    allocate = json.dumps({"strategy": "", "concurrency": 0, "refresh": 0})

    cursor.execute("""
        INSERT INTO inbounds (
            user_id, up, down, total, remark, enable, expiry_time,
            listen, port, protocol, settings, stream_settings, sniffing, allocate,
            created_at, updated_at
        ) VALUES (?, 0, 0, 0, ?, 1, 0, '0.0.0.0', ?, 'vless', ?, ?, ?, ?, strftime('%s', 'now'), strftime('%s', 'now'))
    """, (user_id, remark, port, settings, stream_settings, sniffing, allocate))

    print(f"✅ Inbound '{remark}' created on port {port} with path '{path}'")

def main():
    wait_for_db()
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    # گرفتن اولین کاربر (ادمین)
    cursor.execute("SELECT id FROM users LIMIT 1")
    user = cursor.fetchone()
    if not user:
        print("❌ No user found in database! Please create admin first.")
        conn.close()
        return

    user_id = user[0]
    print(f"👤 Using user_id: {user_id}")

    # لیست گسترده اینباندها (پورت، توضیح، مسیر)
    inbounds_list = [
        (8080, "IRAN-Direct", "/ir"),
        (8081, "Germany-Socks5", "/de"),
        (8082, "France-Socks5", "/fr"),
        (8083, "USA-Socks5", "/us"),
        (8084, "Japan-Socks5", "/jp"),
        (8085, "UK-Socks5", "/uk"),
        (8086, "Netherlands-Socks5", "/nl")
    ]

    for port, remark, path in inbounds_list:
        add_inbound(cursor, user_id, port, remark, path)

    conn.commit()
    conn.close()
    print("🎉 All 7 inbounds processed successfully!")

if __name__ == "__main__":
    main()