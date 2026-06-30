# Documentation - Fonctionnalité Admin AgriWeather

## 📋 Vue d'ensemble

Cette documentation décrit l'implémentation complète de la partie administration pour l'application AgriWeather, incluant tous les fichiers créés, les modèles de données, les services et les écrans.

---

## 🗂️ Fichiers Créés

### 1. Modèles (`lib/models/`)

#### `admin.dart`
Contient trois classes principales :

**`Admin`** - Gestion des administrateurs
- `id`: Identifiant unique
- `nom`: Nom de l'administrateur
- `email`: Email de connexion
- `role`: Rôle ('super_admin', 'admin', 'moderator')
- `createdAt`: Date de création du compte
- `lastLogin`: Dernière connexion
- `isActive`: Statut actif/inactif

**`AdminStats`** - Statistiques globales
- `totalUsers`: Nombre total d'utilisateurs
- `totalParcels`: Nombre total de parcelles
- `totalAlerts`: Nombre total d'alertes
- `activeAlerts`: Alertes actives
- `totalAdvices`: Nombre de conseils
- `notificationsSent`: Notifications envoyées
- `usersByMonth`: Évolution des utilisateurs par mois
- `alertsByType`: Répartition des alertes par type
- `parcelsByCrop`: Répartition des parcelles par culture
- `generatedAt`: Date de génération des stats

**`GlobalNotification`** - Notifications globales
- `id`: Identifiant unique
- `title`: Titre de la notification
- `message`: Contenu de la notification
- `type`: Type ('info', 'warning', 'danger', 'success')
- `targetUserId`: Utilisateur cible (null = tous)
- `adminId`: ID de l'admin créateur
- `createdAt`: Date de création
- `scheduledAt`: Date d'envoi planifié
- `isSent`: Statut d'envoi
- `sentCount`: Nombre d'envois effectués

---

### 2. Services (`lib/services/`)

#### `admin_service.dart`
Service complet pour toutes les opérations admin :

**Authentification**
- `login(email, password)` - Connexion admin
- `registerAdmin(nom, email, password, role)` - Création admin
- `getProfile(adminId)` - Récupération profil

**Gestion des Conseils**
- `getAdvices()` - Liste des conseils
- `createAdvice(title, message, type, adminId)` - Créer un conseil
- `updateAdvice(adviceId, title, message, type)` - Modifier un conseil
- `deleteAdvice(adviceId)` - Supprimer un conseil

**Statistiques**
- `getStats()` - Statistiques complètes
- `getUsersStats()` - Stats utilisateurs
- `getParcelsStats()` - Stats parcelles
- `getAlertsStats()` - Stats alertes

**Notifications Globales**
- `createGlobalNotification(title, message, type, adminId, targetUserId, scheduledAt)` - Créer notification
- `getNotificationsHistory()` - Historique des notifications
- `sendNotificationNow(notificationId)` - Envoyer immédiatement
- `cancelNotification(notificationId)` - Annuler une notification

**Gestion des Admins**
- `getAllAdmins()` - Liste des admins
- `createAdmin(nom, email, password, role)` - Créer un admin
- `updateAdmin(adminId, nom, email, role, isActive)` - Modifier un admin
- `deleteAdmin(adminId)` - Supprimer un admin
- `changeAdminPassword(adminId, newPassword)` - Changer mot de passe

---

### 3. Écrans (`lib/screens/`)

#### `admin_login_screen.dart`
Écran de connexion réservé aux administrateurs
- Formulaire email/mot de passe
- Validation des champs
- Gestion des erreurs
- Navigation vers le dashboard

#### `admin_dashboard_screen.dart`
Tableau de bord principal de l'admin
- Message de bienvenue personnalisé
- Statistiques rapides (4 cartes)
- Menu d'actions (3 boutons principaux)
- Actualisation des données
- Déconnexion

#### `admin_advices_screen.dart`
Gestion complète des conseils agricoles
- Liste des conseils existants
- Création de nouveaux conseils (titre, message, type)
- Suppression de conseils
- Filtrage par type (info, warning, success, danger)
- Interface intuitive avec FAB

#### `admin_stats_screen.dart`
Écran de statistiques détaillées
- Vue d'ensemble (6 cartes statistiques)
- Alertes par type (avec barres de progression)
- Parcelles par culture (avec barres de progression)
- Nouveaux utilisateurs par mois (6 derniers mois)
- Actualisation en temps réel

#### `admin_notifications_screen.dart`
Gestion des notifications globales
- Création de notifications (immédiates ou planifiées)
- Sélection du type de notification
- Planification avec date/heure
- Historique des notifications
- Envoi immédiat de notifications planifiées
- Annulation de notifications
- Compteur d'envois

---

## 🗄️ Structure Base de Données Requise

### Table 1: `admins`
```sql
CREATE TABLE admins (
  id SERIAL PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  mot_de_passe VARCHAR(255) NOT NULL,
  role VARCHAR(50) DEFAULT 'admin',
  is_active BOOLEAN DEFAULT true,
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index pour améliorer les performances
CREATE INDEX idx_admins_email ON admins(email);
CREATE INDEX idx_admins_role ON admins(role);
```

### Table 2: `agricultural_advices`
```sql
CREATE TABLE agricultural_advices (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50) DEFAULT 'info',
  admin_id INTEGER REFERENCES admins(id),
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index
CREATE INDEX idx_advices_type ON agricultural_advices(type);
CREATE INDEX idx_advices_admin ON agricultural_advices(admin_id);
CREATE INDEX idx_advices_created ON agricultural_advices(created_at);
```

### Table 3: `global_notifications`
```sql
CREATE TABLE global_notifications (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50) DEFAULT 'info',
  target_user_id INTEGER REFERENCES users(id),
  admin_id INTEGER REFERENCES admins(id),
  is_sent BOOLEAN DEFAULT false,
  sent_count INTEGER DEFAULT 0,
  scheduled_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  sent_at TIMESTAMP
);

-- Index
CREATE INDEX idx_notifications_admin ON global_notifications(admin_id);
CREATE INDEX idx_notifications_sent ON global_notifications(is_sent);
CREATE INDEX idx_notifications_scheduled ON global_notifications(scheduled_at);
```

### Table 4: `notification_logs` (Optionnel mais recommandé)
```sql
CREATE TABLE notification_logs (
  id SERIAL PRIMARY KEY,
  notification_id INTEGER REFERENCES global_notifications(id),
  user_id INTEGER REFERENCES users(id),
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(50),
  error_message TEXT
);

-- Index
CREATE INDEX idx_notification_logs_notification ON notification_logs(notification_id);
CREATE INDEX idx_notification_logs_user ON notification_logs(user_id);
```

---

## 🔌 Endpoints API à Créer

### Authentification Admin
```
POST   /api/admin/auth/login
POST   /api/admin/auth/register
GET    /api/admin/profile/:id
```

### Gestion des Conseils
```
GET    /api/admin/advices
POST   /api/admin/advices
PUT    /api/admin/advices/:id
DELETE /api/admin/advices/:id
```

### Statistiques
```
GET    /api/admin/stats
GET    /api/admin/stats/users
GET    /api/admin/stats/parcels
GET    /api/admin/stats/alerts
```

### Notifications Globales
```
POST   /api/admin/notifications
GET    /api/admin/notifications/history
POST   /api/admin/notifications/:id/send
DELETE /api/admin/notifications/:id
```

### Gestion des Admins
```
GET    /api/admin/admins
POST   /api/admin/admins
PUT    /api/admin/admins/:id
DELETE /api/admin/admins/:id
PUT    /api/admin/admins/:id/password
```

---

## 🎨 Fonctionnalités Implémentées

### ✅ Gestion des Conseils Agricoles
- Création de conseils avec titre, message et type
- Suppression de conseils
- Interface intuitive avec icônes par type
- Filtrage visuel par catégorie

### ✅ Voir les Statistiques
- Vue d'ensemble avec 6 métriques clés
- Graphiques de progression pour :
  - Alertes par type
  - Parcelles par culture
  - Évolution des utilisateurs
- Actualisation en temps réel
- Export visuel des données

### ✅ Envoyer Notifications Globales
- Notifications immédiates
- Notifications planifiées (date/heure)
- Ciblage : tous les utilisateurs ou utilisateur spécifique
- Types multiples (info, warning, danger, success)
- Historique complet avec statuts
- Gestion des envois (envoyer maintenant, annuler)

---

## 🔐 Sécurité

### Recommandations

1. **Authentification**
   - Utiliser JWT tokens avec expiration
   - Implémenter le refresh token
   - Stocker les tokens de manière sécurisée (flutter_secure_storage)

2. **Autorisation**
   - Vérifier le rôle avant chaque action
   - Implémenter des middlewares sur le backend
   - Logger toutes les actions admin

3. **Validation**
   - Valider toutes les entrées côté backend
   - Sanitize les messages de conseils
   - Limiter la taille des messages

4. **Rate Limiting**
   - Limiter les tentatives de connexion
   - Limiter les envois de notifications
   - Protéger les endpoints sensibles

---

## 📱 Intégration dans l'App

### Navigation vers Admin

Ajouter dans `lib/main.dart` ou depuis un écran de paramètres :

```dart
// Navigation vers login admin
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const AdminLoginScreen(),
  ),
);
```

### Accès depuis le Menu

Dans l'écran principal ou les paramètres, ajouter un bouton :

```dart
ListTile(
  leading: const Icon(Icons.admin_panel_settings),
  title: const Text('Administration'),
  onTap: () {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AdminLoginScreen(),
      ),
    );
  },
)
```

---

## 🚀 Améliorations Futures Recommandées

### 1. Gestion des Admins
- Interface de gestion des comptes admin
- Attribution des rôles et permissions
- Audit log des actions admin

### 2. Conseils Agricoles Avancés
- Catégorisation des conseils (semis, récolte, traitement)
- Association à des cultures spécifiques
- Programmation de conseils saisonniers
- Pièces jointes (images, documents)

### 3. Notifications Intelligentes
- Segmentation des utilisateurs (par région, culture)
- A/B testing des messages
- Statistiques d'ouverture/lecture
- Relances automatiques

### 4. Statistiques Avancées
- Export PDF/Excel des rapports
- Graphiques interactifs (courbes, camemberts)
- Comparaisons temporelles
- Prédictions basées sur l'historique

### 5. Modération
- Validation des conseils avant publication
- Signalement des contenus inappropriés
- Modération des commentaires (si ajoutés)

### 6. Monitoring
- Tableau de bord en temps réel
- Alertes système pour les admins
- Logs détaillés des actions
- Métriques de performance

---

## 🧪 Tests à Effectuer

### Tests Fonctionnels
- [ ] Connexion admin avec identifiants valides
- [ ] Connexion admin avec identifiants invalides
- [ ] Création de conseil
- [ ] Suppression de conseil
- [ ] Création notification immédiate
- [ ] Création notification planifiée
- [ ] Envoi notification planifiée
- [ ] Annulation notification
- [ ] Affichage des statistiques

### Tests d'Intégration
- [ ] Appels API fonctionnels
- [ ] Gestion des erreurs réseau
- [ ] Timeout des requêtes
- [ ] Refresh des données

### Tests de Sécurité
- [ ] Accès refusé sans authentification
- [ ] Accès refusé avec token invalide
- [ ] Validation des rôles
- [ ] Injection SQL (côté backend)

---

## 📦 Dépendances à Ajouter

Dans `pubspec.yaml`, vérifier la présence de :

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0  # Pour les appels API
  intl: ^0.18.0  # Pour le formatage des dates
  flutter_local_notifications: ^16.0.0  # Pour les notifications
  timezone: ^0.9.0  # Pour la gestion des fuseaux horaires
```

---

## 🎯 Prochaines Étapes

1. **Backend** : Créer les endpoints API selon la structure fournie
2. **Base de données** : Exécuter les scripts SQL de création des tables
3. **Tests** : Tester chaque fonctionnalité individuellement
4. **Déploiement** : Configurer les variables d'environnement
5. **Documentation** : Former les administrateurs à l'utilisation

---

## 📞 Support

Pour toute question ou problème :
- Consulter la documentation Flutter officielle
- Vérifier les logs d'erreur dans la console
- Tester les endpoints API avec Postman/Insomnia

---

**Version** : 1.0.0  
**Date** : Juin 2025  
**Auteur** : AgriWeather Team