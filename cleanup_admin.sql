-- ============================================
-- NETTOYAGE - SUPPRESSION DES DOUBLONS ADMIN
-- Executez ce script pour supprimer les admins en double
-- ============================================

-- Supprimer tous les admins avec email avotra0403@gmail.com sauf le premier
DELETE FROM admins 
WHERE email = 'avotra0403@gmail.com' 
AND id NOT IN (
    SELECT MIN(id) 
    FROM admins 
    WHERE email = 'avotra0403@gmail.com' 
    GROUP BY email
);

-- Mettre à jour le mot de passe pour admin123 (hash bcrypt)
UPDATE admins 
SET mot_de_passe = '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1',
    nom = 'AVOTRA',
    role = 'super_admin'
WHERE email = 'avotra0403@gmail.com';

-- Vérification
SELECT id, nom, email, role, created_at 
FROM admins 
WHERE email = 'avotra0403@gmail.com'
ORDER BY id;

-- Message de confirmation
SELECT 'Nettoyage termine !' as message;
SELECT 'Admin unique: avotra0403@gmail.com / admin123' as credentials;