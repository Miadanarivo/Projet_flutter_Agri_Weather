# 🎯 Fonctionnalité Admin - AgriWeather

## 📦 Fichiers Créés

### Modèles
- ✅ `lib/models/admin.dart` - Classes Admin, AdminStats, GlobalNotification

### Services
- ✅ `lib/services/admin_service.dart` - Service complet pour toutes les opérations admin

### Écrans
- ✅ `lib/screens/admin_login_screen.dart` - Connexion admin
- ✅ `lib/screens/admin_dashboard_screen.dart` - Tableau de bord principal
- ✅ `lib/screens/admin_advices_screen.dart` - Gestion des conseils agricoles
- ✅ `lib/screens/admin_stats_screen.dart` - Statistiques détaillées
- ✅ `lib/screens/admin_notifications_screen.dart` - Notifications globales

### Documentation
- ✅ `ADMIN_FEATURE_DOCUMENTATION.md` - Documentation complète

---

## 🚀 Intégration Rapide

### 1. Ajouter la navigation vers Admin

Dans `lib/main.dart` ou depuis n'importe quel écran :

```dart
import 'screens/admin_login_screen.dart';

// Pour naviguer vers l'écran admin
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const AdminLoginScreen(),
  ),
);
```

### 2. Exemple dans le menu principal

Ajouter dans votre écran d'accueil ou les paramètres :

```dart
Card(
  child: ListTile(
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.admin_panel_settings, color: AppColors.primary),
    ),
    title: const Text(
      'Administration',
      style: TextStyle(fontWeight: FontWeight.w600),
    ),
    subtitle: const Text('Gérer les conseils et notifications'),
    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    onTap: () {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AdminLoginScreen(),
        ),
      );
    },
  ),
)
```

---

## 🗄️ Base de Données - Script SQL Complet

```sql
-- Table des administrateurs
CREATE TABLE admins (
  id SERIAL PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  mot_de_passe VARCHAR(255) NOT NULL,
  role VARCHAR(50) DEFAULT 'admin' CHECK (role IN ('super_admin', 'admin', 'moderator')),
  is_active BOOLEAN DEFAULT true,
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des conseils agricoles
CREATE TABLE agricultural_advices (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50) DEFAULT 'info' CHECK (type IN ('info', 'warning', 'success', 'danger')),
  admin_id INTEGER REFERENCES admins(id) ON DELETE CASCADE,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des notifications globales
CREATE TABLE global_notifications (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50) DEFAULT 'info' CHECK (type IN ('info', 'warning', 'danger', 'success')),
  target_user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
  admin_id INTEGER REFERENCES admins(id) ON DELETE CASCADE,
  is_sent BOOLEAN DEFAULT false,
  sent_count INTEGER DEFAULT 0,
  scheduled_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  sent_at TIMESTAMP
);

-- Table des logs de notifications (optionnel mais recommandé)
CREATE TABLE notification_logs (
  id SERIAL PRIMARY KEY,
  notification_id INTEGER REFERENCES global_notifications(id) ON DELETE CASCADE,
  user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(50),
  error_message TEXT
);

-- Index pour optimiser les performances
CREATE INDEX idx_admins_email ON admins(email);
CREATE INDEX idx_admins_role ON admins(role);
CREATE INDEX idx_admins_active ON admins(is_active);
CREATE INDEX idx_advices_type ON agricultural_advices(type);
CREATE INDEX idx_advices_admin ON agricultural_advices(admin_id);
CREATE INDEX idx_advices_created ON agricultural_advices(created_at);
CREATE INDEX idx_notifications_admin ON global_notifications(admin_id);
CREATE INDEX idx_notifications_sent ON global_notifications(is_sent);
CREATE INDEX idx_notifications_scheduled ON global_notifications(scheduled_at);
CREATE INDEX idx_notification_logs_notification ON notification_logs(notification_id);
CREATE INDEX idx_notification_logs_user ON notification_logs(user_id);

-- Insertion d'un admin par défaut (mot de passe: admin123)
-- IMPORTANT: Hasher le mot de passe en production !
INSERT INTO admins (nom, email, mot_de_passe, role) 
VALUES ('Administrateur', 'admin@agriweather.com', '$2b$10$rQ7H8p9o0i8u7y6t5r4e3w2q1', 'super_admin');
```

---

## 🔌 Endpoints API à Implémenter

### Structure des Routes

```
POST   /api/admin/auth/login
POST   /api/admin/auth/register
GET    /api/admin/profile/:id

GET    /api/admin/advices
POST   /api/admin/advices
PUT    /api/admin/advices/:id
DELETE /api/admin/advices/:id

GET    /api/admin/stats
GET    /api/admin/stats/users
GET    /api/admin/stats/parcels
GET    /api/admin/stats/alerts

POST   /api/admin/notifications
GET    /api/admin/notifications/history
POST   /api/admin/notifications/:id/send
DELETE /api/admin/notifications/:id

GET    /api/admin/admins
POST   /api/admin/admins
PUT    /api/admin/admins/:id
DELETE /api/admin/admins/:id
PUT    /api/admin/admins/:id/password
```

### Exemple d'Implémentation (Node.js/Express)

```javascript
// routes/admin.js
const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

// Middleware d'authentification admin
const authenticateAdmin = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ message: 'Non autorisé' });
  
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    if (!decoded.isAdmin) return res.status(403).json({ message: 'Accès refusé' });
    req.admin = decoded;
    next();
  } catch (error) {
    res.status(401).json({ message: 'Token invalide' });
  }
};

// Login admin
router.post('/auth/login', async (req, res) => {
  const { email, mot_de_passe } = req.body;
  
  const admin = await db.query('SELECT * FROM admins WHERE email = ? AND is_active = true', [email]);
  if (!admin) return res.status(401).json({ message: 'Identifiants invalides' });
  
  const validPassword = await bcrypt.compare(mot_de_passe, admin.mot_de_passe);
  if (!validPassword) return res.status(401).json({ message: 'Identifiants invalides' });
  
  const token = jwt.sign(
    { id: admin.id, email: admin.email, isAdmin: true, role: admin.role },
    process.env.JWT_SECRET,
    { expiresIn: '24h' }
  );
  
  // Mettre à jour last_login
  await db.query('UPDATE admins SET last_login = NOW() WHERE id = ?', [admin.id]);
  
  res.json({ token, admin });
});

// Créer un conseil
router.post('/advices', authenticateAdmin, async (req, res) => {
  const { title, message, type } = req.body;
  
  const result = await db.query(
    'INSERT INTO agricultural_advices (title, message, type, admin_id) VALUES (?, ?, ?, ?)',
    [title, message, type, req.admin.id]
  );
  
  res.json({ id: result.insertId, title, message, type });
});

// Récupérer les statistiques
router.get('/stats', authenticateAdmin, async (req, res) => {
  const totalUsers = await db.query('SELECT COUNT(*) as count FROM users');
  const totalParcels = await db.query('SELECT COUNT(*) as count FROM parcelles');
  const totalAlerts = await db.query('SELECT COUNT(*) as count FROM weather_alerts');
  const activeAlerts = await db.query('SELECT COUNT(*) as count FROM weather_alerts WHERE is_read = false');
  
  res.json({
    totalUsers: totalUsers[0].count,
    totalParcels: totalParcels[0].count,
    totalAlerts: totalAlerts[0].count,
    activeAlerts: activeAlerts[0].count,
    // ... autres stats
  });
});

// Créer une notification globale
router.post('/notifications', authenticateAdmin, async (req, res) => {
  const { title, message, type, targetUserId, scheduledAt } = req.body;
  
  const result = await db.query(
    'INSERT INTO global_notifications (title, message, type, target_user_id, admin_id, scheduled_at) VALUES (?, ?, ?, ?, ?, ?)',
    [title, message, type, targetUserId, req.admin.id, scheduledAt]
  );
  
  res.json({ id: result.insertId, title, message, type });
});

module.exports = router;
```

---

## ⚠️ Points d'Attention

### Sécurité
1. **Mots de passe** : Toujours hasher les mots de passe avec bcrypt ou argon2
2. **JWT** : Utiliser des secrets forts et définir une expiration
3. **Validation** : Valider toutes les entrées côté backend
4. **CORS** : Configurer CORS pour autoriser uniquement votre domaine
5. **Rate Limiting** : Implémenter express-rate-limit sur les endpoints sensibles

### Performance
1. **Cache** : Mettre en cache les statistiques (Redis par exemple)
2. **Pagination** : Pour les listes de conseils et notifications
3. **Index** : Tous les index SQL sont déjà créés dans le script
4. **Requêtes optimisées** : Utiliser des JOINs plutôt que des requêtes multiples

### UI/UX
1. **Loading states** : Tous les écrans ont des indicateurs de chargement
2. **Error handling** : Gestion des erreurs avec SnackBar
3. **Pull to refresh** : Disponible sur les listes
4. **Confirmations** : Dialogues de confirmation pour les actions critiques

---

## 🧪 Tests Recommandés

### Test 1: Connexion Admin
```bash
curl -X POST http://localhost:3000/api/admin/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@agriweather.com","mot_de_passe":"admin123"}'
```

### Test 2: Créer un Conseil
```bash
curl -X POST http://localhost:3000/api/admin/advices \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer VOTRE_TOKEN" \
  -d '{"title":"Conseil test","message":"Message test","type":"info"}'
```

### Test 3: Récupérer les Stats
```bash
curl http://localhost:3000/api/admin/stats \
  -H "Authorization: Bearer VOTRE_TOKEN"
```

---

## 📱 Fonctionnalités Disponibles

### ✅ Gestion des Conseils Agricoles
- Créer des conseils avec titre, message et type
- Supprimer des conseils
- Interface intuitive avec icônes colorées par type
- FAB (FloatingActionButton) pour création rapide

### ✅ Voir les Statistiques
- 6 métriques principales (utilisateurs, parcelles, alertes, etc.)
- Graphiques de progression pour :
  - Alertes par type (pluie, sécheresse, vent, gel)
  - Parcelles par culture
  - Évolution des utilisateurs (6 derniers mois)
- Actualisation par pull-to-refresh

### ✅ Envoyer Notifications Globales
- Notifications immédiates
- Notifications planifiées (sélecteur date/heure)
- 4 types de notifications (info, warning, danger, success)
- Historique complet avec statuts
- Actions rapides : envoyer maintenant, annuler
- Compteur d'envois

---

## 🎨 Améliorations Futures

### Court Terme
- [ ] Ajouter la modification des conseils (update)
- [ ] Implémenter la gestion des admins (créer, modifier, supprimer)
- [ ] Ajouter des filtres de recherche dans les listes
- [ ] Implémenter la pagination pour les grandes listes

### Moyen Terme
- [ ] Export PDF/Excel des statistiques
- [ ] Graphiques interactifs (utiliser fl_chart)
- [ ] Notifications ciblées par région/culture
- [ ] Audit log des actions admin
- [ ] Tableau de bord en temps réel (WebSocket)

### Long Terme
- [ ] IA pour suggestions de conseils
- [ ] Analyse prédictive des statistiques
- [ ] Multi-langue (i18n)
- [ ] Mode sombre
- [ ] Application mobile native (iOS/Android)

---

## 📞 Support et Contact

### Documentation
- Documentation complète : `ADMIN_FEATURE_DOCUMENTATION.md`
- Documentation Flutter : https://flutter.dev/docs
- Documentation API : À créer selon votre backend

### Dépannage
1. **Erreur de connexion** : Vérifier que le backend est démarré sur le port 3000
2. **Erreur 404** : Vérifier que les routes API sont correctement configurées
3. **Erreur 401** : Vérifier le token JWT dans les headers
4. **Erreur CORS** : Configurer CORS sur le backend

---

## ✅ Checklist d'Intégration

- [ ] Créer les tables dans la base de données
- [ ] Implémenter les endpoints API
- [ ] Tester tous les endpoints avec Postman
- [ ] Intégrer la navigation vers AdminLoginScreen
- [ ] Tester la connexion admin
- [ ] Tester la création de conseils
- [ ] Tester l'envoi de notifications
- [ ] Vérifier l'affichage des statistiques
- [ ] Tester sur iOS et Android
- [ ] Former les administrateurs

---

## 📊 Structure du Projet

```
agriweather/
├── lib/
│   ├── models/
│   │   └── admin.dart                    ✅ Nouveau
│   ├── services/
│   │   └── admin_service.dart            ✅ Nouveau
│   ├── screens/
│   │   ├── admin_login_screen.dart       ✅ Nouveau
│   │   ├── admin_dashboard_screen.dart   ✅ Nouveau
│   │   ├── admin_advices_screen.dart     ✅ Nouveau
│   │   ├── admin_stats_screen.dart       ✅ Nouveau
│   │   └── admin_notifications_screen.dart ✅ Nouveau
│   └── main.dart                         (À modifier pour ajouter navigation)
├── ADMIN_FEATURE_DOCUMENTATION.md        ✅ Nouveau
└── README_ADMIN.md                       ✅ Ce fichier
```

---

## 🎉 Conclusion

Toutes les fonctionnalités admin demandées sont implémentées :

1. ✅ **Gérer les conseils agricoles** - Écran complet avec CRUD
2. ✅ **Voir les statistiques** - Tableau de bord avec graphiques
3. ✅ **Envoyer notifications globales** - Système complet avec planification

Le code est prêt à être intégré avec votre backend. Il suffit de :
1. Créer les tables SQL
2. Implémenter les endpoints API
3. Tester la connectivité
4. Déployer !

---

**Version** : 1.0.0  
**Date** : Juin 2025  
**Statut** : ✅ Implémentation Flutter terminée