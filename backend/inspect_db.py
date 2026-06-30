import sqlite3, json
conn = sqlite3.connect('database.sqlite')
cur = conn.cursor()
cur.execute("PRAGMA table_info('users')")
print('schema', json.dumps(cur.fetchall(), indent=2, ensure_ascii=False))
cur.execute('SELECT COUNT(*) AS total FROM users')
print('total', cur.fetchone())
cur.execute('SELECT COUNT(*) AS pending FROM users WHERE email_verifie=0')
print('pending', cur.fetchone())
try:
    cur.execute("SELECT COUNT(*) AS admins FROM users WHERE role IN ('admin','super_admin','moderator')")
    print('admins', cur.fetchone())
except Exception as e:
    print('admins-error', e)
conn.close()
