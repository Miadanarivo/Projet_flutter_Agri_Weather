# 🚀 Guide de démarrage rapide - AgriWeather

## 📋 Prérequis

- Node.js installé
- Flutter SDK installé
- Un émulateur Android/iOS ou navigateur Chrome

---

## ⚡ Démarrage en 3 étapes

### Étape 1 : Démarrer le serveur backend

**Option A : Double-clic sur le script**
```
Double-cliquez sur : start_server.bat
```

**Option B : Ligne de commande**
```bash
cd C:\Projet_developpeur\agriweather\backend
node server.js
```

**Vous devriez voir :**
```
✓ Email service connected successfully
Server running on port 3000
API URL: http://localhost:3000/api
```

⚠️ **Gardez ce terminal ouvert !**

---

### Étape 2 : Démarrer l'application Flutter

**Ouvrir un NOUVEAU terminal :**

```bash
cd C:\Projet_developpeur\agriweather
flutter run
```

Ou pour le web :
```bash
flutter run -d chrome
```

---

### Étape 3 : Tester l'application

**1. Inscription :**
- Aller sur "S'inscrire"
- Entrer un nom complet
- Entrer un email Gmail (ex: test@gmail.com)
- Entrer un mot de passe (min 6 caractères)
- Cliquer sur "Créer mon compte"

**2. Vérification email :**
- ✅ Message : "Vérifiez votre email"
- ✅ "Cliquez sur le lien de vérification..."
- ✅ "Vous ne pourrez pas vous connecter tant que..."

**3. Test de connexion SANS vérification :**
- Se déconnecter
- Essayer de se connecter avec le compte non vérifié
- ❌ **BLOQUÉ** : "Email non vérifié"
- ❌ Impossible d'accéder au dashboard

**4. Vérification de l'email :**
- Ouvrir votre boîte mail Gmail
- Cliquer sur le lien de vérification
- ✅ Compte activé

**5. Connexion après vérification :**
- Se connecter avec le compte vérifié
- ✅ Accès au dashboard autorisé

---

## 🔧 Résolution de problèmes

### Erreur : "Failed to fetch" ou "Erreur réseau"

**Cause :** Le serveur backend n'est pas démarré

**Solution :**
1. Vérifier que le terminal du serveur est ouvert
2. Vérifier le message : "Server running on port 3000"
3. Si pas de message, redémarrer le serveur

### Erreur : "Port 3000 already in use"

**Solution :**
```bash
# Arrêter le processus sur le port 3000
taskkill /F /IM node.exe

# Puis redémarrer
node server.js
```

### Erreur : "Email non vérifié" même après avoir cliqué le lien

**Cause :** Le token a expiré (24h) ou est invalide

**Solution :**
- Utiliser "Renvoyer le code" pour recevoir un nouveau lien
- Vérifier les spams/courriers indésirables

---

## 📁 Structure du projet

```
agriweather/
├── backend/
│   ├── server.js          # Serveur API
│   ├── database.js        # Base de données SQLite
│   ├── emailService.js    # Service d'email
│   └── database.sqlite    # Base de données
├── lib/
│   ├── screens/           # Écrans de l'app
│   ├── services/          # Services API
│   ├── utils/             # Validators
│   └── widgets/           # Composants UI
├── start_server.bat       # Script de démarrage
└── DEMARRAGE_RAPIDE.md    # Ce fichier
```

---

## 🎯 Fonctionnalités implémentées

✅ Validations complètes (20+ validators)
✅ Gmail uniquement (pas de test/example/demo)
✅ Système de vérification email obligatoire
✅ Message clair après inscription
✅ Blocage connexion si email non vérifié
✅ Option "Renvoyer le code"
✅ Design moderne avec gradient
✅ Responsive (mobile + desktop)
✅ Admin panel avec gestion utilisateurs

---

## 🔐 Comptes de test

**Admin :**
- Email : avotra0403@gmail.com
- Mot de passe : admin123
- Rôle : super_admin (accès complet)

**Utilisateur normal :**
- Créer un nouveau compte via l'inscription
- Vérifier l'email pour activer

---

## 📞 Support

En cas de problème :
1. Vérifier que le serveur est démarré (port 3000)
2. Vérifier la console du navigateur/émulateur
3. Vérifier les logs du serveur backend

---

**Bon développement ! 🌾**