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
        "decryption": "none",
        "fallbacks": []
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
    
    # ستون‌های جدید نسخه 3x-ui (بدون allocate)
    try:
        cursor.execute("""
            INSERT INTO inbounds (
                user_id, up, down, total, remark, enable, expiry_time,
                listen, port, protocol, settings, stream_settings, sniffing,
                created_at, updated_at
            ) VALUES (?, 0, 0, 0, ?, 1, 0, '0.0.0.0', ?, 'vless', ?, ?, ?, 
                strftime('%s', 'now'), strftime('%s', 'now'))
        """, (user_id, remark, port, settings, stream_settings, sniffing))
        print(f"✅ Inbound '{remark}' created on port {port} with path '{path}'")
    except sqlite3.OperationalError as e:
        # اگر ستون‌های دیگری وجود نداشتند، با ستون‌های اصلی امتحان کن
        print(f"⚠️ Trying simplified insert: {e}")
        cursor.execute("""
            INSERT INTO inbounds (
                user_id, up, down, total, remark, enable, expiry_time,
                listen, port, protocol, settings, stream_settings, sniffing
            ) VALUES (?, 0, 0, 0, ?, 1, 0, '0.0.0.0', ?, 'vless', ?, ?, ?)
        """, (user_id, remark, port, settings, stream_settings, sniffing))
        print(f"✅ Inbound '{remark}' created on port {port} with path '{path}' (simplified)")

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

    # لیست اینباندها
    inbounds_list = [
        (8080, "IRAN-Direct", "/ir"),
        (8081, "Germany-Socks5", "/de"),
        (8082, "France-Socks5", "/fr")
    ]

    for port, remark, path in inbounds_list:
        add_inbound(cursor, user_id, port, remark, path)

    conn.commit()
    conn.close()
    print("🎉 All inbounds processed successfully!")

if __name__ == "__main__":
    main()
