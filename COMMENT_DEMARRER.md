# ⚠️ IMPORTANT : Comment démarrer le serveur

## Le serveur backend doit être démarré MANUELLEMENT

### Méthode 1 : Double-clic (PLUS SIMPLE)

1. **Allez dans le dossier** : `C:\Projet_developpeur\agriweather\`
2. **Double-cliquez sur** : `start_server.bat`
3. **Une fenêtre noire s'ouvre** - gardez-la ouverte
4. Vous devriez voir : `Server running on port 3000`

---

### Méthode 2 : Si double-clic ne marche pas

**Ouvrez PowerShell ou CMD et tapez :**

```bash
# Aller dans le dossier backend
cd C:\Projet_developpeur\agriweather\backend

# Démarrer le serveur
node server.js
```

**Si vous avez une erreur "node n'est pas reconnu" :**

1. **Réinstallez Node.js** depuis https://nodejs.org/
2. **Ou ajoutez Node.js au PATH** :
   - Cherchez "Modifier les variables d'environnement"
   - Ajoutez le chemin de Node.js (ex: `C:\Program Files\nodejs\`)

---

### Méthode 3 : Utiliser npx (si Node.js est installé)

```bash
cd C:\Projet_developpeur\agriweather\backend
npx server.js
```

---

## ✅ Vérification

Une fois démarré, vous devez voir :

```
✓ Email service connected successfully
Server running on port 3000
API URL: http://localhost:3000/api
```

**Gardez cette fenêtre ouverte pendant que vous utilisez l'application !**

---

## 🚀 Puis démarrez Flutter

**Dans un NOUVEAU terminal :**

```bash
cd C:\Projet_developpeur\agriweather
flutter run -d chrome
```

---

## ❌ Si vous avez toujours "Failed to fetch"

Cela signifie que le serveur n'est pas démarré. Vérifiez :

1. ✅ La fenêtre noire du serveur est ouverte ?
2. ✅ Vous voyez "Server running on port 3000" ?
3. ✅ Le port 3000 n'est pas bloqué par un firewall ?

---

**Besoin d'aide ? Vérifiez le fichier DEMARRAGE_RAPIDE.md**