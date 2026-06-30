const sqlite3 = require('sqlite3').verbose();
const db = new sqlite3.Database('database.sqlite', sqlite3.OPEN_READONLY, (e) => {
  if (e) { console.error(e); process.exit(1); }
  db.all("PRAGMA table_info('users')", [], (err, rows) => {
    if (err) { console.error(err); process.exit(1); }
    console.log('schema', JSON.stringify(rows, null, 2));
    db.all('SELECT COUNT(*) AS total FROM users', [], (e2, row2) => {
      if (e2) { console.error(e2); process.exit(1); }
      console.log('total', row2);
      db.all('SELECT COUNT(*) AS pending FROM users WHERE email_verifie=0', [], (e3, row3) => {
        if (e3) { console.error(e3); process.exit(1); }
        console.log('pending', row3);
        db.all("SELECT COUNT(*) AS admins FROM users WHERE role IN ('admin','super_admin','moderator')", [], (e4, row4) => {
          if (e4) { console.error(e4); process.exit(1); }
          console.log('admins', row4);
          db.close();
        });
      });
    });
  });
});
