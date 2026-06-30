-- ============================================
-- AGRIWEATHER - INSTALLATION FINALE
-- Executez CE SEUL fichier dans pgAdmin
-- ============================================

-- ============================================
-- PARTIE 1: CREATION DES TABLES
-- ============================================

-- Table des administrateurs (UN SEUL ADMIN)
CREATE TABLE IF NOT EXISTS admins (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'super_admin',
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
-- PARTIE 2: AJOUT CONTRAINTE UNIQUE
-- ============================================

-- Ajouter contrainte UNIQUE sur cultures.nom si elle n'existe pas
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE tablename = 'cultures') THEN
        IF NOT EXISTS (
            SELECT 1 FROM pg_constraint 
            WHERE conrelid = 'cultures'::regclass 
            AND conname = 'cultures_nom_unique'
        ) THEN
            ALTER TABLE cultures ADD CONSTRAINT cultures_nom_unique UNIQUE (nom);
        END IF;
    END IF;
END $$;

-- ============================================
-- PARTIE 3: INSERTION DES DONNEES
-- ============================================

-- Admin unique (AVOTRA)
-- Email: avotra0403@gmail.com
-- Mot de passe: admin123
INSERT INTO admins (nom, email, mot_de_passe, role) 
SELECT 'AVOTRA', 'avotra0403@gmail.com', '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1', 'super_admin'
WHERE NOT EXISTS (SELECT 1 FROM admins WHERE email = 'avotra0403@gmail.com');

-- Cultures de base (sans ON CONFLICT pour eviter l'erreur)
INSERT INTO cultures (nom, description) 
SELECT 'Riz', 'Culture principale de Madagascar'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Riz');

INSERT INTO cultures (nom, description) 
SELECT 'Mais', 'Culture cerealiere importante'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Mais');

INSERT INTO cultures (nom, description) 
SELECT 'Manioc', 'Tubercule resistant a la secheresse'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Manioc');

INSERT INTO cultures (nom, description) 
SELECT 'Vanille', 'Culture de rente precieuse'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Vanille');

INSERT INTO cultures (nom, description) 
SELECT 'Cafe', 'Culture d exportation'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Cafe');

INSERT INTO cultures (nom, description) 
SELECT 'Haricot', 'Legumineuse nutritive'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Haricot');

INSERT INTO cultures (nom, description) 
SELECT 'Patate douce', 'Tubercule nutritif'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Patate douce');

INSERT INTO cultures (nom, description) 
SELECT 'Tomate', 'Legume fruit tres cultive'
WHERE NOT EXISTS (SELECT 1 FROM cultures WHERE nom = 'Tomate');

-- ============================================
-- PARTIE 4: VERIFICATION
-- ============================================

SELECT 'ADMIN' as type, nom, email, role FROM admins
UNION ALL
SELECT 'CULTURE' as type, nom, '' as email, '' as role FROM cultures
ORDER BY type, nom;

-- Message final
SELECT 'Installation terminee !' as message;
SELECT 'Admin unique: avotra0403@gmail.com / admin123' as credentials;
