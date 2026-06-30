-- ============================================
-- AGRIWEATHER - INSTALLATION COMPLETE
-- Executez CE SEUL fichier dans pgAdmin
-- ============================================

-- ============================================
-- PARTIE 1: CREATION DES TABLES
-- ============================================

-- Table des administrateurs
CREATE TABLE IF NOT EXISTS admins (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'admin',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des cultures
CREATE TABLE IF NOT EXISTS cultures (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    description TEXT,
    image_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des conseils agricoles
CREATE TABLE IF NOT EXISTS conseils_agricoles (
    id SERIAL PRIMARY KEY,
    culture_id INTEGER REFERENCES cultures(id),
    condition_meteo VARCHAR(100),
    conseil TEXT NOT NULL,
    priorite INTEGER DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des parcelles
CREATE TABLE IF NOT EXISTS parcelles (
    id SERIAL PRIMARY KEY,
    utilisateur_id INTEGER,
    nom VARCHAR(100) NOT NULL,
    surface DECIMAL(10,2),
    culture VARCHAR(100),
    localisation VARCHAR(255),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des alertes
CREATE TABLE IF NOT EXISTS alertes (
    id SERIAL PRIMARY KEY,
    parcelle_id INTEGER REFERENCES parcelles(id),
    utilisateur_id INTEGER,
    type VARCHAR(100),
    message TEXT,
    lu BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des notifications
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    utilisateur_id INTEGER,
    titre VARCHAR(255),
    message TEXT,
    lu BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- PARTIE 2: INSERTION DES DONNEES
-- ============================================

-- Admin par defaut
INSERT INTO admins (nom, email, mot_de_passe, role) 
SELECT 'Admin AgriWeather', 'admin@agriweather.com', '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1', 'super_admin'
WHERE NOT EXISTS (SELECT 1 FROM admins WHERE email = 'admin@agriweather.com');

-- Cultures de base
INSERT INTO cultures (nom, description) VALUES
('Riz', 'Culture principale de Madagascar')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Mais', 'Culture cerealiere importante')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Manioc', 'Tubercule resistant a la secheresse')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Vanille', 'Culture de rente precieuse')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Cafe', 'Culture d exportation')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Haricot', 'Legumineuse nutritive')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Patate douce', 'Tubercule nutritif')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Tomate', 'Legume fruit tres cultive')
ON CONFLICT (nom) DO NOTHING;

-- ============================================
-- PARTIE 3: VERIFICATION
-- ============================================

SELECT 'ADMIN' as type, nom, email, role FROM admins
UNION ALL
SELECT 'CULTURE' as type, nom, '' as email, '' as role FROM cultures
ORDER BY type, nom;

-- Message final
SELECT 'Installation terminee !' as message;
SELECT 'Admin: admin@agriweather.com / admin123' as credentials;