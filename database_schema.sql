-- ============================================
-- BASE DE DONNÉES AGRIWEATHER - SCHÉMA COMPLET
-- ============================================

-- Table des administrateurs
CREATE TABLE IF NOT EXISTS admins (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'admin' CHECK (role IN ('super_admin', 'admin', 'moderator')),
    is_active BOOLEAN DEFAULT true,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des cultures
CREATE TABLE IF NOT EXISTS cultures (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    image_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des conseils agricoles
CREATE TABLE IF NOT EXISTS conseils_agricoles (
    id SERIAL PRIMARY KEY,
    culture_id INTEGER REFERENCES cultures(id) ON DELETE CASCADE,
    condition_meteo VARCHAR(100),
    conseil TEXT NOT NULL,
    priorite INTEGER DEFAULT 1 CHECK (priorite BETWEEN 1 AND 5),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des parcelles (si elle n'existe pas déjà)
CREATE TABLE IF NOT EXISTS parcelles (
    id SERIAL PRIMARY KEY,
    utilisateur_id INTEGER REFERENCES utilisateurs(id) ON DELETE CASCADE,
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
    parcelle_id INTEGER REFERENCES parcelles(id) ON DELETE CASCADE,
    utilisateur_id INTEGER REFERENCES utilisateurs(id) ON DELETE CASCADE,
    type VARCHAR(100) NOT NULL,
    severite VARCHAR(50) DEFAULT 'info' CHECK (severite IN ('info', 'warning', 'danger', 'critical')),
    message TEXT NOT NULL,
    lu BOOLEAN DEFAULT FALSE,
    weather_data JSONB,
    expires_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des notifications
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    utilisateur_id INTEGER REFERENCES utilisateurs(id) ON DELETE CASCADE,
    titre VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    lu BOOLEAN DEFAULT FALSE,
    type VARCHAR(50) DEFAULT 'info',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des notifications globales (pour les admins)
CREATE TABLE IF NOT EXISTS global_notifications (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'info' CHECK (type IN ('info', 'warning', 'danger', 'success')),
    target_user_id INTEGER REFERENCES utilisateurs(id) ON DELETE SET NULL,
    admin_id INTEGER REFERENCES admins(id) ON DELETE CASCADE,
    is_sent BOOLEAN DEFAULT false,
    sent_count INTEGER DEFAULT 0,
    scheduled_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP
);

-- Table des logs de notifications (optionnel mais recommandé)
CREATE TABLE IF NOT EXISTS notification_logs (
    id SERIAL PRIMARY KEY,
    notification_id INTEGER REFERENCES global_notifications(id) ON DELETE CASCADE,
    user_id INTEGER REFERENCES utilisateurs(id) ON DELETE CASCADE,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50),
    error_message TEXT
);

-- ============================================
-- INDEX POUR OPTIMISER LES PERFORMANCES
-- ============================================

CREATE INDEX IF NOT EXISTS idx_admins_email ON admins(email);
CREATE INDEX IF NOT EXISTS idx_admins_role ON admins(role);
CREATE INDEX IF NOT EXISTS idx_admins_active ON admins(is_active);

CREATE INDEX IF NOT EXISTS idx_cultures_nom ON cultures(nom);

CREATE INDEX IF NOT EXISTS idx_conseils_culture ON conseils_agricoles(culture_id);
CREATE INDEX IF NOT EXISTS idx_conseils_priorite ON conseils_agricoles(priorite);

CREATE INDEX IF NOT EXISTS idx_parcelles_utilisateur ON parcelles(utilisateur_id);

CREATE INDEX IF NOT EXISTS idx_alertes_utilisateur ON alertes(utilisateur_id);
CREATE INDEX IF NOT EXISTS idx_alertes_parcelle ON alertes(parcelle_id);
CREATE INDEX IF NOT EXISTS idx_alertes_lu ON alertes(lu);
CREATE INDEX IF NOT EXISTS idx_alertes_created ON alertes(created_at);

CREATE INDEX IF NOT EXISTS idx_notifications_utilisateur ON notifications(utilisateur_id);
CREATE INDEX IF NOT EXISTS idx_notifications_lu ON notifications(lu);

CREATE INDEX IF NOT EXISTS idx_global_notifications_admin ON global_notifications(admin_id);
CREATE INDEX IF NOT EXISTS idx_global_notifications_sent ON global_notifications(is_sent);
CREATE INDEX IF NOT EXISTS idx_global_notifications_scheduled ON global_notifications(scheduled_at);

CREATE INDEX IF NOT EXISTS idx_notification_logs_notification ON notification_logs(notification_id);
CREATE INDEX IF NOT EXISTS idx_notification_logs_user ON notification_logs(user_id);

-- ============================================
-- COLONNES SUPPLÉMENTAIRES UTILISATEURS
-- ============================================

-- Ajouter des colonnes à la table utilisateurs (si elle existe)
DO $$ 
BEGIN
    -- Vérifier si la table utilisateurs existe
    IF EXISTS (SELECT FROM pg_tables WHERE tablename = 'utilisateurs') THEN
        -- Ajouter les colonnes si elles n'existent pas
        IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid = 'utilisateurs'::regclass AND attname = 'email_verifie') THEN
            ALTER TABLE utilisateurs ADD COLUMN email_verifie BOOLEAN DEFAULT FALSE;
        END IF;
        
        IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid = 'utilisateurs'::regclass AND attname = 'code_reset') THEN
            ALTER TABLE utilisateurs ADD COLUMN code_reset VARCHAR(6);
        END IF;
        
        IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid = 'utilisateurs'::regclass AND attname = 'code_reset_expiry') THEN
            ALTER TABLE utilisateurs ADD COLUMN code_reset_expiry TIMESTAMP;
        END IF;
        
        IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid = 'utilisateurs'::regclass AND attname = 'photo_url') THEN
            ALTER TABLE utilisateurs ADD COLUMN photo_url VARCHAR(255);
        END IF;
        
        IF NOT EXISTS (SELECT FROM pg_attribute WHERE attrelid = 'utilisateurs'::regclass AND attname = 'localisation') THEN
            ALTER TABLE utilisateurs ADD COLUMN localisation VARCHAR(255);
        END IF;
    END IF;
END $$;

-- ============================================
-- INSERTION DES DONNÉES INITIALES
-- ============================================

-- Admin par défaut (mot de passe: admin123 hashé avec bcrypt)
-- IMPORTANT: En production, utilisez un vrai hash bcrypt !
INSERT INTO admins (nom, email, mot_de_passe, role) 
VALUES ('Admin AgriWeather', 'admin@agriweather.com', '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1', 'super_admin')
ON CONFLICT (email) DO NOTHING;

-- Cultures de base pour Madagascar
INSERT INTO cultures (nom, description) VALUES
('Riz', 'Culture principale de Madagascar, cultivée dans les rizières des hauts plateaux')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Maïs', 'Culture céréalière importante, résiste bien à la sécheresse')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Manioc', 'Tubercule résistant à la sécheresse, aliment de base')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Vanille', 'Culture de rente précieuse, Madagascar est le 1er producteur mondial')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Café', 'Culture d exportation de haute qualité')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Haricot', 'Légumineuse nutritive, améliore la fertilité des sols')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Patate douce', 'Tubercule nutritif, résiste aux conditions difficiles')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO cultures (nom, description) VALUES
('Tomate', 'Légume fruit très cultivé à Madagascar')
ON CONFLICT (nom) DO NOTHING;

-- ============================================
-- VUES UTILES (OPTIONNEL)
-- ============================================

-- Vue pour les statistiques des conseils par culture
CREATE OR REPLACE VIEW vue_conseils_par_culture AS
SELECT 
    c.nom as culture_nom,
    COUNT(ca.id) as nombre_conseils,
    AVG(ca.priorite) as priorite_moyenne
FROM cultures c
LEFT JOIN conseils_agricoles ca ON c.id = ca.culture_id AND ca.is_active = true
GROUP BY c.id, c.nom
ORDER BY nombre_conseils DESC;

-- Vue pour les alertes récentes
CREATE OR REPLACE VIEW vue_alertes_recentes AS
SELECT 
    a.id,
    a.type,
    a.severite,
    a.message,
    a.lu,
    a.created_at,
    u.nom as utilisateur_nom,
    p.nom as parcelle_nom
FROM alertes a
LEFT JOIN utilisateurs u ON a.utilisateur_id = u.id
LEFT JOIN parcelles p ON a.parcelle_id = p.id
WHERE a.created_at >= NOW() - INTERVAL '30 days'
ORDER BY a.created_at DESC;

-- Vue pour les statistiques globales
CREATE OR REPLACE VIEW vue_statistiques_globales AS
SELECT 
    (SELECT COUNT(*) FROM utilisateurs) as total_utilisateurs,
    (SELECT COUNT(*) FROM parcelles) as total_parcelles,
    (SELECT COUNT(*) FROM alertes WHERE created_at >= NOW() - INTERVAL '30 days') as alertes_30_jours,
    (SELECT COUNT(*) FROM alertes WHERE lu = FALSE) as alertes_non_lues,
    (SELECT COUNT(*) FROM conseils_agricoles WHERE is_active = true) as conseils_actifs,
    (SELECT COUNT(*) FROM global_notifications WHERE is_sent = true) as notifications_envoyees;

-- ============================================
-- TRIGGERS (OPTIONNEL)
-- ============================================

-- Trigger pour mettre à jour updated_at automatiquement
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Appliquer le trigger aux tables concernées
DROP TRIGGER IF EXISTS update_admins_updated_at ON admins;
CREATE TRIGGER update_admins_updated_at 
    BEFORE UPDATE ON admins 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_conseils_updated_at ON conseils_agricoles;
CREATE TRIGGER update_conseils_updated_at 
    BEFORE UPDATE ON conseils_agricoles 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- FIN DU SCRIPT
-- ============================================

-- Vérification des tables créées
SELECT 
    tablename as table_name,
    pg_size_pretty(pg_total_relation_size(quote_ident(tablename)::regclass)) as taille
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY tablename;

-- Message de confirmation
DO $$
BEGIN
    RAISE NOTICE '✅ Base de données AgriWeather créée avec succès !';
    RAISE NOTICE '📊 Tables créées: admins, cultures, conseils_agricoles, parcelles, alertes, notifications, global_notifications, notification_logs';
    RAISE NOTICE '👤 Admin par défaut: admin@agriweather.com / admin123';
    RAISE NOTICE '🌾 Cultures insérées: 8 cultures malgaches';
END $$;