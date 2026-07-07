const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const bcrypt = require('bcryptjs');

const dbPath = process.env.DB_PATH || path.join(__dirname, 'database.sqlite');

class Database {
  constructor() {
    this.db = new sqlite3.Database(dbPath, (err) => {
      if (err) {
        console.error('Error opening database:', err);
      } else {
        console.log('Connected to SQLite database');
        this.initTables();
      }
    });
  }

  initTables() {
    // Users table with email verification
    const createUsersTable = `
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        mot_de_passe TEXT NOT NULL,
        email_verifie BOOLEAN DEFAULT 0,
        role TEXT DEFAULT 'user',
        email_verification_token TEXT,
        email_verification_expires DATETIME,
        reset_password_token TEXT,
        reset_password_expires DATETIME,
        phone TEXT,
        region TEXT,
        cultures TEXT,
        notifications_enabled BOOLEAN DEFAULT 1,
        profile_image TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `;

    // Password reset codes table
    const createResetCodesTable = `
      CREATE TABLE IF NOT EXISTS reset_codes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        code TEXT NOT NULL,
        expires DATETIME NOT NULL,
        used BOOLEAN DEFAULT 0,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `;

    this.db.serialize(() => {
      this.db.run(createUsersTable, (err) => {
        if (err) {
          console.error('Error creating users table:', err);
        } else {
          console.log('Users table ready');
          // Ensure legacy databases get the `role` and profile columns if missing
          this.db.all("PRAGMA table_info('users')", (pragErr, rows) => {
            if (pragErr) {
              console.error('Error checking users table schema:', pragErr);
              return;
            }
            const hasRole = rows.some((col) => col.name === 'role');
            if (!hasRole) {
              this.db.run("ALTER TABLE users ADD COLUMN role TEXT DEFAULT 'user'", (alterErr) => {
                if (alterErr) {
                  console.error('Error adding role column to users table:', alterErr);
                } else {
                  console.log('Added missing role column to users table');
                  // Ensure existing rows have a non-null role value
                  this.db.run("UPDATE users SET role = 'user' WHERE role IS NULL", (updateErr) => {
                    if (updateErr) console.error('Error updating existing users role values:', updateErr);
                  });
                }
              });
            }

            const hasPhone = rows.some((col) => col.name === 'phone');
            if (!hasPhone) {
              this.db.run("ALTER TABLE users ADD COLUMN phone TEXT", () => console.log('Added missing phone column to users table'));
            }
            
            const hasRegion = rows.some((col) => col.name === 'region');
            if (!hasRegion) {
              this.db.run("ALTER TABLE users ADD COLUMN region TEXT", () => console.log('Added missing region column to users table'));
            }
            
            const hasCultures = rows.some((col) => col.name === 'cultures');
            if (!hasCultures) {
              this.db.run("ALTER TABLE users ADD COLUMN cultures TEXT", () => console.log('Added missing cultures column to users table'));
            }

            const hasNotificationsEnabled = rows.some((col) => col.name === 'notifications_enabled');
            if (!hasNotificationsEnabled) {
              this.db.run("ALTER TABLE users ADD COLUMN notifications_enabled BOOLEAN DEFAULT 1", () => console.log('Added missing notifications_enabled column to users table'));
            }
            
            const hasProfileImage = rows.some((col) => col.name === 'profile_image');
            if (!hasProfileImage) {
              this.db.run("ALTER TABLE users ADD COLUMN profile_image TEXT", () => console.log('Added missing profile_image column to users table'));
            }
          });
        }
      });

    this.db.run(createResetCodesTable, (err) => {
      if (err) console.error('Error creating reset_codes table:', err);
      else console.log('Reset codes table ready');
    });

    const createParcelsTable = `
      CREATE TABLE IF NOT EXISTS parcels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        area REAL NOT NULL,
        crop_type TEXT NOT NULL,
        location TEXT NOT NULL,
        soil_type TEXT,
        planting_date DATETIME,
        expected_harvest_date DATETIME,
        notes TEXT,
        status TEXT DEFAULT 'active',
        latitude REAL,
        longitude REAL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `;

    this.db.run(createParcelsTable, (err) => {
      if (err) console.error('Error creating parcels table:', err);
      else console.log('Parcels table ready');
    });

    // Create default admin user
    this.createDefaultAdmin();
    });
  }

  async createDefaultAdmin() {
    const adminEmail = 'avotra0403@gmail.com';
    const adminPassword = bcrypt.hashSync('admin123', 10);
    const adminName = 'AVOTRA';

    const query = `
      INSERT OR IGNORE INTO users (nom, email, mot_de_passe, email_verifie, role)
      VALUES (?, ?, ?, 1, 'super_admin')
    `;

    this.db.run(query, [adminName, adminEmail, adminPassword], function(err) {
      if (err) {
        console.error('Error creating admin user:', err);
      } else {
        console.log('✓ Default admin user created (avotra0403@gmail.com / admin123)');
      }
    });
  }

  // User methods
  async createUser(nom, email, mot_de_passe) {
    return new Promise((resolve, reject) => {
      const hashedPassword = bcrypt.hashSync(mot_de_passe, 10);
      const query = `
        INSERT INTO users (nom, email, mot_de_passe, email_verifie, role)
        VALUES (?, ?, ?, 0, 'user')
      `;
      this.db.run(query, [nom, email, hashedPassword], function(err) {
        if (err) {
          if (err.message.includes('UNIQUE constraint failed')) {
            reject({ error: 'Cet email est déjà utilisé' });
          } else {
            reject({ error: err.message });
          }
        } else {
          resolve({ id: this.lastID, email, nom });
        }
      });
    });
  }

  async findUserByEmail(email) {
    return new Promise((resolve, reject) => {
      const query = 'SELECT * FROM users WHERE email = ?';
      this.db.get(query, [email], (err, row) => {
        if (err) reject({ error: err.message });
        else resolve(row);
      });
    });
  }

  async updateProfile(id, profile) {
    return new Promise((resolve, reject) => {
      const query = `
        UPDATE users
        SET nom = ?, phone = ?, region = ?, cultures = ?, notifications_enabled = ?, profile_image = ?, updated_at = CURRENT_TIMESTAMP
        WHERE id = ?
      `;
      const culturesStr = Array.isArray(profile.cultures) ? JSON.stringify(profile.cultures) : profile.cultures;
      this.db.run(
        query,
        [
          profile.nom,
          profile.phone,
          profile.region,
          culturesStr,
          profile.notificationsEnabled ? 1 : 0,
          profile.profileImage,
          id
        ],
        function (err) {
          if (err) reject({ error: err.message });
          else resolve(this.changes > 0);
        }
      );
    });
  }

  async verifyEmail(token) {
    return new Promise((resolve, reject) => {
      const query = `
        UPDATE users 
        SET email_verifie = 1, email_verification_token = NULL
        WHERE email_verification_token = ? AND email_verification_expires > datetime('now')
      `;
      this.db.run(query, [token], function(err) {
        if (err) reject({ error: err.message });
        else resolve(this.changes > 0);
      });
    });
  }

  async setResetCode(email, code, expires) {
    return new Promise((resolve, reject) => {
      // Invalidate old codes
      this.db.run(
        'UPDATE reset_codes SET used = 1 WHERE email = ? AND used = 0',
        [email],
        (err) => {
          if (err) {
            reject({ error: err.message });
            return;
          }

          // Insert new code
          const query = `
            INSERT INTO reset_codes (email, code, expires)
            VALUES (?, ?, ?)
          `;
          this.db.run(query, [email, code, expires], function(err) {
            if (err) reject({ error: err.message });
            else resolve(true);
          });
        }
      );
    });
  }

  async verifyResetCode(email, code) {
    return new Promise((resolve, reject) => {
      const query = `
        SELECT * FROM reset_codes 
        WHERE email = ? AND code = ? AND used = 0 AND expires > datetime('now')
        ORDER BY created_at DESC LIMIT 1
      `;
      this.db.get(query, [email, code], (err, row) => {
        if (err) reject({ error: err.message });
        else resolve(row);
      });
    });
  }

  async markCodeAsUsed(id) {
    return new Promise((resolve, reject) => {
      const query = 'UPDATE reset_codes SET used = 1 WHERE id = ?';
      this.db.run(query, [id], function(err) {
        if (err) reject({ error: err.message });
        else resolve(this.changes > 0);
      });
    });
  }

  async updatePassword(email, newPassword) {
    return new Promise((resolve, reject) => {
      const hashedPassword = bcrypt.hashSync(newPassword, 10);
      const query = 'UPDATE users SET mot_de_passe = ? WHERE email = ?';
      this.db.run(query, [hashedPassword, email], function(err) {
        if (err) reject({ error: err.message });
        else resolve(this.changes > 0);
      });
    });
  }

  async validatePassword(email, password) {
    return new Promise((resolve, reject) => {
      const query = 'SELECT * FROM users WHERE email = ?';
      this.db.get(query, [email], async (err, row) => {
        if (err) reject({ error: err.message });
        else if (!row) reject({ error: 'Email ou mot de passe incorrect' });
        else {
          const validPassword = bcrypt.compareSync(password, row.mot_de_passe);
          if (validPassword) {
            resolve(row);
          } else {
            reject({ error: 'Email ou mot de passe incorrect' });
          }
        }
      });
    });
  }

  async createParcel(parcel) {
    return new Promise((resolve, reject) => {
      const query = `
        INSERT INTO parcels (name, area, crop_type, location, soil_type, planting_date, expected_harvest_date, notes, status, latitude, longitude)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `;
      this.db.run(
        query,
        [
          parcel.name,
          parcel.area,
          parcel.cropType,
          parcel.location,
          parcel.soilType,
          parcel.plantingDate,
          parcel.expectedHarvestDate,
          parcel.notes,
          parcel.status,
          parcel.latitude,
          parcel.longitude,
        ],
        function(err) {
          if (err) reject({ error: err.message });
          else resolve({ id: this.lastID, ...parcel });
        },
      );
    });
  }

  async getAllParcels() {
    return new Promise((resolve, reject) => {
      const query = 'SELECT * FROM parcels ORDER BY created_at DESC';
      this.db.all(query, (err, rows) => {
        if (err) reject({ error: err.message });
        else resolve(rows);
      });
    });
  }

  async getParcelById(id) {
    return new Promise((resolve, reject) => {
      const query = 'SELECT * FROM parcels WHERE id = ?';
      this.db.get(query, [id], (err, row) => {
        if (err) reject({ error: err.message });
        else resolve(row);
      });
    });
  }

  async updateParcel(id, parcel) {
    return new Promise((resolve, reject) => {
      const query = `
        UPDATE parcels
        SET name = ?, area = ?, crop_type = ?, location = ?, soil_type = ?, planting_date = ?, expected_harvest_date = ?, notes = ?, status = ?, latitude = ?, longitude = ?, updated_at = CURRENT_TIMESTAMP
        WHERE id = ?
      `;
      this.db.run(
        query,
        [
          parcel.name,
          parcel.area,
          parcel.cropType,
          parcel.location,
          parcel.soilType,
          parcel.plantingDate,
          parcel.expectedHarvestDate,
          parcel.notes,
          parcel.status,
          parcel.latitude,
          parcel.longitude,
          id,
        ],
        function(err) {
          if (err) reject({ error: err.message });
          else resolve({ id, ...parcel });
        },
      );
    });
  }

  async deleteParcel(id) {
    return new Promise((resolve, reject) => {
      const query = 'DELETE FROM parcels WHERE id = ?';
      this.db.run(query, [id], function(err) {
        if (err) reject({ error: err.message });
        else resolve(this.changes > 0);
      });
    });
  }

  close() {
    this.db.close();
  }
}

module.exports = new Database();