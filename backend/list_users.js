const sqlite3 = require('sqlite3').verbose();
const db = new sqlite3.Database('database.sqlite', sqlite3.OPEN_READONLY, (e) => {
  if (e) { console.error(e); process.exit(1); }
  db.all("SELECT id, nom, email, role, email_verifie, created_at FROM users ORDER BY id", (err, rows) => {
    if (err) { console.error(err); process.exit(1); }
    console.log('users_count', rows.length);
    rows.forEach(r => console.log(r));
    db.close();
  });
});
