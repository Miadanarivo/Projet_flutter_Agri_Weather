# AgriWeather Backend API

Backend API pour l'application AgriWeather avec système d'authentification complet incluant:
- Vérification d'email obligatoire
- Réinitialisation de mot de passe par code de vérification
- Authentification JWT

## 📋 Prérequis

- Node.js (v14 ou supérieur)
- npm ou yarn
- Un compte Gmail pour l'envoi d'emails

## 🚀 Installation

### 1. Installer les dépendances

```bash
cd backend
npm install
```

### 2. Configurer les variables d'environnement

Copiez le fichier `.env.example` vers `.env`:

```bash
cp .env.example .env
```

### 3. Configurer Gmail pour l'envoi d'emails

**ÉTAPE CRITIQUE - Ne pas sauter!**

Pour utiliser Gmail, vous devez créer un "App Password":

1. **Activez l'authentification à 2 facteurs** sur votre compte Google:
   - Allez sur https://myaccount.google.com/security
   - Activez "Validation en deux étapes"

2. **Générez un mot de passe d'application:**
   - Allez sur https://myaccount.google.com/apppasswords
   - Sélectionnez "Mail" comme application
   - Sélectionnez "Autre (nom personnalisé)" et tapez "AgriWeather"
   - Cliquez sur "Générer"
   - Copiez le mot de passe à 16 caractères (sans espaces)

3. **Mettez à jour le fichier `.env`:**

```env
EMAIL_SERVICE=gmail
EMAIL_USER=votre_email@gmail.com
EMAIL_PASS=votre_mot_de_passe_app_16_caracteres
```

### 4. Démarrer le serveur

**Mode développement (avec redémarrage automatique):**
```bash
npm run dev
```

**Mode production:**
```bash
npm start
```

Le serveur démarrera sur `http://localhost:3000`

## 📡 API Endpoints

### Authentification

#### `POST /api/auth/register`
Crée un nouveau compte utilisateur et envoie un email de vérification.

**Request:**
```json
{
  "nom": "Jean Dupont",
  "email": "jean@example.com",
  "mot_de_passe": "motdepasse123"
}
```

**Response (201):**
```json
{
  "message": "Inscription réussie ! Un email de vérification a été envoyé...",
  "userId": 1,
  "email": "jean@example.com"
}
```

#### `GET /api/auth/verify-email?token=xxx`
Vérifie l'email de l'utilisateur avec le token reçu par email.

#### `POST /api/auth/login`
Connecte un utilisateur (seulement si email vérifié).

**Request:**
```json
{
  "email": "jean@example.com",
  "mot_de_passe": "motdepasse123"
}
```

**Response (200):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "nom": "Jean Dupont",
    "email": "jean@example.com"
  }
}
```

**Response (403) si email non vérifié:**
```json
{
  "error": "Votre email n'a pas été vérifié...",
  "emailNotVerified": true
}
```

#### `POST /api/auth/forgot-password`
Envoie un code de réinitialisation à l'email.

**Request:**
```json
{
  "email": "jean@example.com"
}
```

**Response:**
```json
{
  "message": "Un code de vérification a été envoyé...",
  "email": "jean@example.com"
}
```

#### `POST /api/auth/reset-password`
Réinitialise le mot de passe avec le code reçu par email.

**Request:**
```json
{
  "email": "jean@example.com",
  "code": "123456",
  "mot_de_passe": "nouveaumotdepasse"
}
```

**Response:**
```json
{
  "message": "Mot de passe modifié avec succès !"
}
```

### Utilitaires

#### `GET /api/health`
Vérifie que le serveur fonctionne.

#### `GET /api/user/profile`
Récupère le profil utilisateur (nécessite le token JWT).

**Headers:**
```
Authorization: Bearer <token>
```

## 🔒 Sécurité

- Les mots de passe sont hashés avec bcrypt (10 rounds)
- Les tokens JWT expirent après 24h
- Les codes de réinitialisation expirent après 15 minutes
- Les tokens de vérification d'email expirent après 24 heures
- Un seul code de réinitialisation actif à la fois par email

## 🗄️ Base de données

Le projet utilise SQLite avec deux tables:

### `users`
- id, nom, email, mot_de_passe
- email_verifie (booléen)
- email_verification_token, email_verification_expires
- reset_password_token, reset_password_expires
- created_at, updated_at

### `reset_codes`
- id, email, code, expires, used
- created_at

## 🐛 Dépannage

### Les emails ne sont pas envoyés

1. Vérifiez que vous utilisez un "App Password" Gmail (pas votre mot de passe normal)
2. Vérifiez que l'authentification à 2 facteurs est activée
3. Vérifiez les logs du serveur pour les erreurs détaillées
4. Testez la connexion email avec: `node -e "require('./emailService').verifyConnection()"`

### Erreur de connexion à la base de données

- Vérifiez les permissions du dossier backend
- Supprimez le fichier `database.sqlite` et redémarrez le serveur

### Port déjà utilisé

Changez le port dans le fichier `.env`:
```env
PORT=3001
```

## 📝 Notes importantes

1. **Changez le JWT_SECRET en production!** Utilisez une clé forte et unique.
2. **Ne commitez jamais le fichier `.env`** dans git.
3. **En production**, utilisez un service email professionnel (SendGrid, Mailgun, etc.) au lieu de Gmail.
4. **Pour le déploiement**, configurez HTTPS et un nom de domaine.

## 🔧 Configuration pour production

### Variables d'environnement recommandées pour la production:

```env
NODE_ENV=production
PORT=3000
JWT_SECRET=<clé_jwt_très_sécurisée_générée_aléatoirement>
EMAIL_SERVICE=sendgrid  # ou votre service préféré
EMAIL_USER=your_production_email
EMAIL_PASS=your_production_email_password
FRONTEND_URL=https://votre-domaine.com
```

### Utilisation avec SendGrid (recommandé pour la production):

```env
EMAIL_SERVICE=sendgrid
EMAIL_USER=apikey
EMAIL_PASS=votre_clé_api_sendgrid
```

Ajoutez dans `emailService.js`:
```javascript
if (process.env.EMAIL_SERVICE === 'sendgrid') {
  this.transporter = nodemailer.createTransporter({
    service: 'SendGrid',
    auth: {
      user: process.env.EMAIL_USER,
      pass: process.env.EMAIL_PASS,
    },
  });
}
```

## 📞 Support

Pour toute question ou problème, consultez la documentation ou contactez l'équipe de développement.