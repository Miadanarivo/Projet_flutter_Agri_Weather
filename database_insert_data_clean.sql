-- ============================================
-- INSERTION DES DONNEES - AGRIWEATHER
-- Executez ce script APRES database_schema.sql
-- ============================================

-- ============================================
-- 1. ADMIN PAR DEFAUT
-- ============================================

INSERT INTO admins (nom, email, mot_de_passe, role) 
SELECT 'Admin AgriWeather', 'admin@agriweather.com', '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1', 'super_admin'
WHERE NOT EXISTS (SELECT 1 FROM admins WHERE email = 'admin@agriweather.com');

-- ============================================
-- 2. CONTRAINTE UNIQUE SUR CULTURES
-- ============================================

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
-- 3. INSERER LES CULTURES
-- ============================================

INSERT INTO cultures (nom, description) VALUES
('Riz', 'Culture principale de Madagascar, cultivee dans les rizieres des hauts plateaux')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Mais', 'Culture cerealiere importante, resiste bien a la secheresse')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Manioc', 'Tubercule resistant a la secheresse, aliment de base')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Vanille', 'Culture de rente precieuse, Madagascar est le 1er producteur mondial')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Cafe', 'Culture d exportation de haute qualite')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Haricot', 'Legumineuse nutritive, ameliore la fertilite des sols')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Patate douce', 'Tubercule nutritif, resiste aux conditions difficiles')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

INSERT INTO cultures (nom, description) VALUES
('Tomate', 'Legume fruit tres cultive a Madagascar')
ON CONFLICT (nom) DO UPDATE SET description = EXCLUDED.description;

-- ============================================
-- 4. CONSEILS AGRICOLES EXEMPLES
-- ============================================

DO $$
DECLARE
    admin_id_var INTEGER;
    riz_id INTEGER;
    mais_id INTEGER;
    vanille_id INTEGER;
BEGIN
    SELECT id INTO admin_id_var FROM admins WHERE email = 'admin@agriweather.com' LIMIT 1;
    SELECT id INTO riz_id FROM cultures WHERE nom = 'Riz' LIMIT 1;
    SELECT id INTO mais_id FROM cultures WHERE nom = 'Mais' LIMIT 1;
    SELECT id INTO vanille_id FROM cultures WHERE nom = 'Vanille' LIMIT 1;
    
    IF admin_id_var IS NOT NULL AND riz_id IS NOT NULL THEN
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (riz_id, 'pluie_forte', 'Drainer les rizieres pour eviter l''exces d''eau. Verifier les canaux d''irrigation.', 4, admin_id_var)
        ON CONFLICT DO NOTHING;
        
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (riz_id, 'secheresse', 'Maintenir une lame d''eau de 5-10cm. Irriguer tot le matin ou tard le soir.', 5, admin_id_var)
        ON CONFLICT DO NOTHING;
        
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (riz_id, 'gel', 'Proteger les jeunes plants avec des baches. Eviter les semis precoces.', 3, admin_id_var)
        ON CONFLICT DO NOTHING;
    END IF;
    
    IF admin_id_var IS NOT NULL AND mais_id IS NOT NULL THEN
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (mais_id, 'secheresse', 'Pailler le sol pour conserver l''humidite. Arroser au pied des plants.', 4, admin_id_var)
        ON CONFLICT DO NOTHING;
        
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (mais_id, 'vent_fort', 'Tuteurer les plants. Recolter les epis murs rapidement.', 3, admin_id_var)
        ON CONFLICT DO NOTHING;
    END IF;
    
    IF admin_id_var IS NOT NULL AND vanille_id IS NOT NULL THEN
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (vanille_id, 'humidite_elevee', 'Assurer une bonne ventilation. Traiter contre les champignons.', 4, admin_id_var)
        ON CONFLICT DO NOTHING;
        
        INSERT INTO conseils_agricoles (culture_id, condition_meteo, conseil, priorite, admin_id) VALUES
        (vanille_id, 'pluie_forte', 'Proteger les plants avec des abris temporaires.', 3, admin_id_var)
        ON CONFLICT DO NOTHING;
    END IF;
END $$;

-- ============================================
-- 5. VERIFICATION
-- ============================================

SELECT 'ADMIN' as type, nom, email, role FROM admins
UNION ALL
SELECT 'CULTURE' as type, nom, '' as email, '' as role FROM cultures
ORDER BY type, nom;

-- Installation terminee
SELECT 'Installation terminee avec succes !' as message;
SELECT 'Admin: admin@agriweather.com / admin123' as credentials;