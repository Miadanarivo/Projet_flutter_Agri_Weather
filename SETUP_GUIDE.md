# Guide d'installation complet - AgriWeather avec vérification d'email

Ce guide vous explique comment installer et configurer l'application AgriWeather avec le système de vérification d'email et de réinitialisation de mot de passe.

## 📋 Prérequis

- **Flutter SDK** (v3.12.1 ou supérieur)
- **Node.js** (v14 ou supérieur)
- **npm** ou **yarn**
- **Un compte Gmail** pour l'envoi d'emails
- **Android Studio** ou **VS Code** avec extensions Flutter

## 🏗️ Architecture du système

```
agriweather/
├── backend/                 # API Node.js/Express
│   ├── server.js           # Serveur principal
│   ├── database.js         # Gestion base de données SQLite
│   ├── emailService.js     # Service d'envoi d'emails
│   ├── package.json        # Dépendances backend
│   └── .env                # Configuration (à créer)
│
└── lib/                    # Application Flutter
    ├── screens/
    │   ├── register_screen.dart      # Inscription avec vérification email
    │   ├── login_screen.dart         # Connexion avec vérification
    │   ├── forgot_password_screen.dart  # Mot de passe oublié
    │   └── reset_password_screen.dart   # Réinitialisation avec code
    └── services/
        └── api_service.dart          # Communication avec le backend
```

## 🚀 Installation étape par étape

### Étape 1 : Installer le backend

#### 1.1. Ouvrir un terminal dans le dossier backend

```bash
cd backend
```

#### 1.2. Installer les dépendances

```bash
npm install
```

Cela installera :
- express : Serveur web
- cors : Gestion des requêtes cross-origin
- bcryptjs : Hashage des mots de passe
- jsonwebtoken : Authentification JWT
- sqlite3 : Base de données
- nodemailer : Envoi d'emails
- dotenv : Gestion des variables d'environnement
- express-validator : Validation des données

#### 1.3. Configurer Gmail pour l'envoi d'emails

**⚠️ ÉTAPE CRITIQUE - Ne pas sauter!**

Pour utiliser Gmail, vous devez créer un "Mot de passe d'application" :

1. **Activez l'authentification à 2 facteurs** sur votre compte Google :
   - Allez sur https://myaccount.google.com/security
   - Activez "Validation en deux étapes"

2. **Générez un mot de passe d'application** :
   - Allez sur https://myaccount.google.com/apppasswords
   - Cliquez sur "Sélectionner une application" → "Mail"
   - Cliquez sur "Sélectionner un appareil" → "Autre (nom personnalisé)"
   - Tapez "AgriWeather" et cliquez sur "Générer"
   - **Copiez le mot de passe à 16 caractères** (sans espaces)

3. **Modifiez le fichier `.env`** dans le dossier backend :

```env
# Ouvrez backend/.env avec un éditeur de texte

# Remplacez ces lignes :
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=your_16_character_app_password

# Par vos vraies informations :
EMAIL_USER=votre_vrai_email@gmail.com
EMAIL_PASS=xxxx xxxx xxxx xxxx  (sans espaces)
```

**Exemple :**
```env
EMAIL_SERVICE=gmail
EMAIL_USER=jean.dupont@gmail.com
EMAIL_PASS=abcdefghijklmnop  (16 caractères sans espaces)
```

#### 1.4. Démarrer le serveur backend

**Option A - Mode développement (avec redémarrage automatique) :**
```bash
npm run dev
```

**Option B - Mode production :**
```bash
npm start
```

Vous devriez voir :
```
Server running on port 3000
API URL: http://localhost:3000/api
✓ Email service connected successfully
```

✅ **Le backend est maintenant opérationnel !**

---

### Étape 2 : Configurer l'application Flutter

#### 2.1. Ouvrir le projet Flutter

```bash
# Depuis la racine du projet
cd ..
code .  # ou ouvrez avec Android Studio
```

#### 2.2. Vérifier la configuration

Ouvrez `lib/services/api_service.dart` et vérifiez que l'URL pointe vers votre backend :

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

Si votre backend est sur un autre appareil (ex: téléphone Android), remplacez `localhost` par l'IP de votre ordinateur :

```dart
// Exemple si votre ordinateur a l'IP 192.168.1.100
static const String baseUrl = 'http://192.168.1.100:3000/api';
```

#### 2.3. Installer les dépendances Flutter

```bash
flutter pub get
```

#### 2.4. Lancer l'application

**Sur un émulateur Android :**
```bash
flutter run
```

**Sur un appareil physique :**
```bash
flutter run
```

---

## 📱 Fonctionnalités implémentées

### 1. Inscription avec vérification d'email

**Processus :**
1. L'utilisateur remplit le formulaire d'inscription (nom, email, mot de passe)
2. Le backend vérifie si l'email existe déjà
3. Si l'email n'existe pas → Création du compte
4. Un email de vérification est envoyé à l'adresse email
5. L'utilisateur voit un message : "Un email de vérification a été envoyé"
6. **L'utilisateur ne peut PAS se connecter tant qu'il n'a pas vérifié son email**

**Message d'erreur si email déjà utilisé :**
```
"Cet email est déjà utilisé"
```

### 2. Vérification d'email

**Processus :**
1. L'utilisateur reçoit un email avec un lien de vérification
2. Il clique sur le lien
3. Son compte est activé (email_verifie = true)
4. Il peut maintenant se connecter

**Si l'utilisateur essaie de se connecter sans avoir vérifié :**
- Un dialogue s'affiche : "Email non vérifié"
- L'email concerné est affiché
- Deux options : "Annuler" ou "Renvoyer le code"

### 3. Mot de passe oublié avec code de vérification

**Processus :**
1. L'utilisateur clique sur "Mot de passe oublié ?"
2. Il entre son adresse email
3. Il clique sur "Envoyer le code"
4. Un code à 6 chiffres est envoyé par email
5. Le code expire après 15 minutes
6. L'utilisateur saisit le code + nouveau mot de passe
7. Si le code est valide → Mot de passe modifié
8. L'utilisateur est redirigé vers la page de connexion

**Sécurité :**
- Le code expire après 15 minutes
- Un seul code actif à la fois par email
- L'ancien code est invalidé lorsqu'un nouveau est demandé

### 4. Connexion

**Deux cas possibles :**

**Cas 1 - Email vérifié :**
- Connexion réussie
- Redirection vers le tableau de bord

**Cas 2 - Email non vérifié :**
- Message d'erreur : "Votre email n'a pas été vérifié"
- Dialogue avec option pour renvoyer le code

---

## 🧪 Tester l'application

### Test 1 : Inscription avec email valide

1. Lancez l'application
2. Cliquez sur "S'inscrire"
3. Remplissez le formulaire avec un email Gmail valide
4. Cliquez sur "Créer mon compte"
5. **Résultat attendu :** Message "Inscription réussie ! Un email de vérification a été envoyé"
6. Vérifiez votre boîte mail (et les spams)
7. Cliquez sur le lien de vérification
8. Essayez de vous connecter → **Ça devrait fonctionner**

### Test 2 : Inscription avec email déjà utilisé

1. Essayez de vous inscrire avec le même email
2. **Résultat attendu :** Erreur "Cet email est déjà utilisé"

### Test 3 : Connexion sans vérification d'email

1. Inscrivez-vous avec un nouvel email
2. **Ne cliquez PAS sur le lien de vérification**
3. Essayez de vous connecter
4. **Résultat attendu :** Dialogue "Email non vérifié"

### Test 4 : Mot de passe oublié

1. Cliquez sur "Mot de passe oublié ?"
2. Entrez votre email
3. Cliquez sur "Envoyer le code"
4. Vérifiez votre email pour le code à 6 chiffres
5. Entrez le code + nouveau mot de passe
6. **Résultat attendu :** "Mot de passe modifié avec succès"
7. Connectez-vous avec le nouveau mot de passe

### Test 5 : Code invalide ou expiré

1. Demandez un code de réinitialisation
2. Attendez 15 minutes (ou utilisez un mauvais code)
3. Essayez de réinitialiser le mot de passe
4. **Résultat attendu :** Erreur "Code invalide ou expiré"

---

## 🔧 Dépannage

### Problème 1 : Les emails ne sont pas envoyés

**Solutions :**
1. Vérifiez que vous utilisez un "App Password" Gmail (pas votre mot de passe normal)
2. Vérifiez que l'authentification à 2 facteurs est activée
3. Vérifiez les logs du serveur backend
4. Vérifiez que le port 3000 n'est pas bloqué par le firewall
5. Testez la connexion email :
   ```bash
   node -e "require('./emailService').verifyConnection()"
   ```

### Problème 2 : Erreur de connexion au backend

**Solutions :**
1. Vérifiez que le serveur backend est démarré (`npm run dev`)
2. Vérifiez que le port 3000 est disponible
3. Si vous utilisez un émulateur Android, assurez-vous que `localhost` fonctionne
4. Si vous utilisez un appareil physique, utilisez l'IP de votre ordinateur

### Problème 3 : L'application Flutter ne compile pas

**Solutions :**
```bash
# Nettoyer le projet
flutter clean

# Récupérer les dépendances
flutter pub get

# Vérifier les erreurs
flutter analyze
```

### Problème 4 : Base de données corrompue

**Solution :**
```bash
# Supprimez le fichier de base de données
rm backend/database.sqlite

# Redémarrez le serveur
npm run dev
```

---

## 📊 Structure de la base de données

### Table `users`
| Colonne | Type | Description |
|---------|------|-------------|
| id | INTEGER | Identifiant unique (auto-incrémenté) |
| nom | TEXT | Nom complet de l'utilisateur |
| email | TEXT | Adresse email (unique) |
| mot_de_passe | TEXT | Mot de passe hashé (bcrypt) |
| email_verifie | BOOLEAN | Email vérifié ou non (0 ou 1) |
| email_verification_token | TEXT | Token de vérification d'email |
| email_verification_expires | DATETIME | Date d'expiration du token |
| reset_password_token | TEXT | Token de réinitialisation |
| reset_password_expires | DATETIME | Date d'expiration du token |
| created_at | DATETIME | Date de création |
| updated_at | DATETIME | Date de dernière modification |

### Table `reset_codes`
| Colonne | Type | Description |
|---------|------|-------------|
| id | INTEGER | Identifiant unique |
| email | TEXT | Email de l'utilisateur |
| code | TEXT | Code à 6 chiffres |
| expires | DATETIME | Date d'expiration du code |
| used | BOOLEAN | Code utilisé ou non |
| created_at | DATETIME | Date de création |

---

## 🔒 Sécurité

### Mesures implémentées :

1. **Hashage des mots de passe** : bcrypt avec 10 rounds
2. **Vérification d'email obligatoire** : Impossible de se connecter sans vérifier
3. **Codes de réinitialisation temporaires** : Expire après 15 minutes
4. **Tokens JWT** : Expire après 24 heures
5. **Validation des entrées** : Côté backend avec express-validator
6. **Pas de révélation d'information** : Le système ne dit pas si un email existe lors de la réinitialisation

### Bonnes pratiques à suivre :

1. **Changez le JWT_SECRET en production** :
   ```env
   JWT_SECRET=une_clé_très_longue_et_aléatoire_à_générer
   ```

2. **Utilisez HTTPS en production**

3. **Utilisez un service email professionnel** (SendGrid, Mailgun) au lieu de Gmail pour la production

4. **Ne commitez jamais le fichier `.env`** dans git

5. **Limitez le taux de requêtes** pour éviter les attaques par force brute

---

## 🚀 Déploiement en production

### Option 1 : Déploiement sur un VPS (DigitalOcean, AWS, etc.)

1. **Préparez le serveur :**
   ```bash
   # Installez Node.js
   curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
   sudo apt-get install -y nodejs
   
   # Installez PM2 pour gérer le processus
   sudo npm install -g pm2
   ```

2. **Déployez le backend :**
   ```bash
   # Sur votre serveur
   git clone <votre-repo>
   cd agriweather/backend
   npm install --production
   pm2 start server.js --name agriweather-api
   ```

3. **Configurez Nginx comme reverse proxy :**
   ```nginx
   server {
       listen 80;
       server_name votre-domaine.com;
       
       location /api {
           proxy_pass http://localhost:3000/api;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_cache_bypass $http_upgrade;
       }
   }
   ```

4. **Configurez HTTPS avec Let's Encrypt :**
   ```bash
   sudo apt-get install certbot python3-certbot-nginx
   sudo certbot --nginx -d votre-domaine.com
   ```

### Option 2 : Déploiement sur Heroku

1. **Créez un fichier `Procfile` dans backend/ :**
   ```
   web: node server.js
   ```

2. **Déployez :**
   ```bash
   heroku create agriweather-api
   heroku config:set EMAIL_USER=votre_email@gmail.com
   heroku config:set EMAIL_PASS=votre_app_password
   git push heroku main
   ```

### Option 3 : Déploiement sur Railway/Render

1. **Connectez votre repository GitHub**
2. **Configurez les variables d'environnement**
3. **Déployez automatiquement**

---

## 📝 Checklist de vérification

Avant de déployer en production, vérifiez :

- [ ] Le serveur backend fonctionne correctement
- [ ] Les emails sont envoyés avec succès
- [ ] L'inscription bloque les emails non vérifiés
- [ ] La vérification d'email fonctionne
- [ ] Le mot de passe oublié envoie un code
- [ ] Le code de réinitialisation fonctionne
- [ ] Le code expire après 15 minutes
- [ ] Les mots de passe sont hashés en base de données
- [ ] Le JWT_SECRET est changé en production
- [ ] HTTPS est configuré
- [ ] Le fichier `.env` n'est pas dans git
- [ ] Les logs sont activés pour le debugging

---

## 🆘 Support

### En cas de problème :

1. **Consultez les logs du backend** : Les erreurs sont détaillées dans le terminal
2. **Vérifiez la console Flutter** : Les erreurs réseau sont affichées
3. **Testez l'API directement** avec Postman ou curl :
   ```bash
   curl -X POST http://localhost:3000/api/auth/register \
     -H "Content-Type: application/json" \
     -d '{"nom":"Test","email":"test@gmail.com","mot_de_passe":"test123"}'
   ```

### Ressources utiles :

- Documentation Flutter : https://flutter.dev/docs
- Documentation Node.js : https://nodejs.org/docs
- Nodemailer : https://nodemailer.com/
- SQLite : https://www.sqlite.org/docs.html

---

## 🎉 Félicitations !

Vous avez maintenant une application AgriWeather complète avec :
- ✅ Vérification d'email obligatoire
- ✅ Inscription bloquée si email non vérifié
- ✅ Réinitialisation de mot de passe par code
- ✅ Système d'authentification sécurisé
- ✅ Interface utilisateur intuitive

**Bon développement ! 🌾🌤️**