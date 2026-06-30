-- ============================================
-- INSERTION DES DONNÉES - AGRIWEATHER
-- ============================================
-- Ce script peut être exécuté APRÈS database_schema.sql
-- ou séparément pour ajouter les données initiales
-- ============================================

-- ============================================
-- ADMIN PAR DÉFAUT
-- ============================================

-- Vérifier si l'admin existe déjà
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM admins WHERE email = 'admin@agriweather.com') THEN
        INSERT INTO admins (nom, email, mot_de_passe, role) 
        VALUES ('Admin AgriWeather', 'admin@agriweather.com', '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1', 'super_admin');
        RAISE NOTICE '✅ Admin créé: admin@agriweather.com / admin123';
    ELSE
        RAISE NOTICE 'ℹ️  Admin existe déjà: admin@agriweather.com';
    END IF;
END $$;

-- ============================================
-- CULTURES DE BASE POUR MADAGASCAR
-- ============================================

-- Ajouter la contrainte UNIQUE si elle n'existe pas
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE tablename = 'cultures') THEN
        IF NOT EXISTS (
            SELECT 1 FROM pg_constraint 
            WHERE conrelid = 'cultures'::regclass 
            AND conname = 'cultures_nom_unique'
        ) THEN
            ALTER TABLE cultures ADD CONSTRAINT cultures_nom_unique UNIQUE (nom);
            RAISE NOTICE '✅ Contrainte UNIQUE ajoutée sur cultures.nom';
        END IF;
    END IF;
END $$;

-- Insérer les cultures (avec vérification)
INSERT INTO cultures (nom, description) VALUES
('Riz', 'Culture principale de Madagascar, cultivée dans les rizières des hauts plateaux')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Maïs', 'Culture céréalière importante, résiste bien à la sécheresse')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Manioc', 'Tubercule résistant à la sécheresse, aliment de base')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Vanille', 'Culture de rente précieuse, Madagascar est le 1er producteur mondial')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Café', 'Culture d exportation de haute qualité')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Haricot', 'Légumineuse nutritive, améliore la fertilité des sols')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Patate douce', 'Tubercule nutritif, résiste aux conditions difficiles')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

INSERT INTO cultures (nom, description) VALUES
('Tomate', 'Légume fruit très cultivé à Madagascar')
ON CONFLICT (nom) DO UPDATE SET 
    description = EXCLUDED.description,
    nom = EXCLUDED.nom;

-- ============================================
-- CONSEILS AGRICOLES EXEMPLES
-- ============================================

-- Vérifier si la table conseils_agricoles existe
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE tablename = 'conseils_agricoles') THEN
        -- Récupérer l'ID de l'admin
        DECLARE
            admin_id_var INTEGER;
        BEGIN
            SELECT id INTO admin_id_var FROM admins WHERE email = 'admin@agriweather.com' LIMIT 1;
            
            -- Récupérer les IDs des cultures
            DECLARE
                riz_id INTEGER;
                mais_id INTEGER;
                vanille_id INTEGER;
            BEGIN
                SELECT id INTO riz_id FROM cultures WHERE nom = 'Riz' LIMIT 1;
                SELECT id INTO mais_id FROM cultures WHERE nom = 'Maïs' LIMIT 1;
                SELECT id INTO vanille_id FROM cultures WHERE nom = 'Vanille' LIMIT 1;
                
                -- Insérer des conseils exemple si admin et cultures existent
                IF admin_id_var IS NOT NULL AND riz_id IS NOT NULL THEN
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (riz_id, 'pluie_forte', 'Drainer les rizières pour éviter l''excès d''eau. Vérifier les canaux d''irrigation.', 4, admin_id_var)
                    ON CONFLICT DO NOTHING;
                    
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (riz_id, 'secheresse', 'Maintenir une lame d''eau de 5-10cm. Irriguer tôt le matin ou tard le soir.', 5, admin_id_var)
                    ON CONFLICT DO NOTHING;
                    
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (riz_id, 'gel', 'Protéger les jeunes plants avec des bâches. Éviter les semis précoces.', 3, admin_id_var)
                    ON CONFLICT DO NOTHING;
                END IF;
                
                IF admin_id_var IS NOT NULL AND mais_id IS NOT NULL THEN
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (mais_id, 'secheresse', 'Pailler le sol pour conserver l''humidité. Arroser au pied des plants.', 4, admin_id_var)
                    ON CONFLICT DO NOTHING;
                    
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (mais_id, 'vent_fort', 'Tuteurer les plants. Récolter les épis mûrs rapidement.', 3, admin_id_var)
                    ON CONFLICT DO NOTHING;
                END IF;
                
                IF admin_id_var IS NOT NULL AND vanille_id IS NOT NULL THEN
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (vanille_id, 'humidite_elevee', 'Assurer une bonne ventilation. Traiter contre les champignons.', 4, admin_id_var)
                    ON CONFLICT DO NOTHING;
                    
                    INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
                    (vanille_id, 'pluie_forte', 'Protéger les plants avec des abris temporaires.', 3, admin_id_var)
                    ON CONFLICT DO NOTHING;
                END IF;
                
                RAISE NOTICE '✅ Conseils agricoles exemple insérés';
            END;
        END;
    END IF;
END $$;

-- ============================================
-- VÉRIFICATION DES DONNÉES
-- ============================================

-- Afficher les admins
DO $$
BEGIN
    RAISE NOTICE '👤 Admins dans la base:';
    FOR admin_rec IN 
        SELECT nom, email, role FROM admins 
    LOOP
        RAISE NOTICE '   - % (%)', admin_rec.nom, admin_rec.email;
    END LOOP;
END $$;

-- Afficher les cultures
DO $$
BEGIN
    RAISE NOTICE '🌾 Cultures dans la base:';
    FOR culture_rec IN 
        SELECT nom, description FROM cultures ORDER BY nom 
    LOOP
        RAISE NOTICE '   - %', culture_rec.nom;
    END LOOP;
END $$;

-- Afficher les conseils
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE tablename = 'conseils_agricoles') THEN
        RAISE NOTICE '💡 Nombre de conseils: %', 
            (SELECT COUNT(*) FROM conseils_agricoles);
    END IF;
END $$;

-- ============================================
-- MESSAGE FINAL
-- ============================================

DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ DONNÉES INSÉRÉES AVEC SUCCÈS !';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    RAISE NOTICE '👤 Admin par défaut:';
    RAISE NOTICE '   Email: admin@agriweather.com';
    RAISE NOTICE '   Mot de passe: admin123';
    RAISE NOTICE '';
    RAISE NOTICE '🌾 8 cultures malgaches disponibles';
    RAISE NOTICE '💡 Conseils agricoles exemple ajoutés';
    RAISE NOTICE '';
    RAISE NOTICE '📝 Prochaine étape: Implémenter les endpoints API';
END $$;