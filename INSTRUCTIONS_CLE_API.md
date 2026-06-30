# 🔑 Configuration de la clé API Google Maps

## ⚠️ PROBLÈME ACTUEL

L'erreur `Cannot read properties of undefined (reading 'maps')` apparaît parce que **la clé API Google Maps actuelle n'est pas valide**.

**Clé actuelle (invalide) :** `AIzaSyD-9tSrke72PouQMnMX-a7eZSW0jkFMBWY`

---

## ✅ SOLUTION EN 3 ÉTAPES

### Étape 1 : Obtenir une clé API Google Maps (5 minutes)

1. **Aller sur Google Cloud Console**
   - Ouvrir : https://console.cloud.google.com/
   - Se connecter avec un compte Google

2. **Créer un projet**
   - Cliquer sur "Sélectionner un projet" (en haut)
   - Cliquer sur "Nouveau projet"
   - Nom : `AgriWeather`
   - Cliquer sur "Créer"

3. **Activer les APIs**
   - Menu > "APIs & Services" > "Bibliothèque"
   - Rechercher `Maps JavaScript API`
   - Cliquer sur "Activer"
   - Répéter pour `Maps SDK for Android` et `Maps SDK for iOS`

4. **Créer une clé API**
   - Menu > "APIs & Services" > "Identifiants"
   - Cliquer sur "Créer des identifiants" > "Clé API"
   - **COPIER la clé** (elle commence par `AIza...`)

### Étape 2 : Remplacer la clé dans le projet

Remplacer `AIzaSyD-9tSrke72PouQMnMX-a7eZSW0jkFMBWY` par **votre nouvelle clé** dans :

#### Fichier 1 : Android
**Chemin :** `android/app/src/main/AndroidManifest.xml`

Trouver cette ligne :
```xml
android:value="AIzaSyD-9tSrke72PouQMnMX-a7eZSW0jkFMBWY"
```

Remplacer par :
```xml
android:value="VOTRE_NOUVELLE_CLE_API_ICI"
```

#### Fichier 2 : iOS
**Chemin :** `ios/Runner/AppDelegate.swift`

Trouver cette ligne :
```swift
GMSServices.provideAPIKey("AIzaSyD-9tSrke72PouQMnMX-a7eZSW0jkFMBWY")
```

Remplacer par :
```swift
GMSServices.provideAPIKey("VOTRE_NOUVELLE_CLE_API_ICI")
```

#### Fichier 3 : Web
**Chemin :** `web/index.html`

Trouver cette ligne :
```html
<script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyD-9tSrke72PouQMnMX-a7eZSW0jkFMBWY"></script>
```

Remplacer par :
```html
<script src="https://maps.googleapis.com/maps/api/js?key=VOTRE_NOUVELLE_CLE_API_ICI"></script>
```

### Étape 3 : Tester

```bash
flutter run -d chrome
```

La carte devrait s'afficher avec les 3 marqueurs de parcelles.

---

## 📋 RÉSUMÉ RAPIDE

| Action | Détail |
|--------|--------|
| **Aller sur** | https://console.cloud.google.com/ |
| **Créer un projet** | Nom : `AgriWeather` |
| **Activer APIs** | Maps JavaScript API, Maps SDK for Android, Maps SDK for iOS |
| **Créer clé** | APIs & Services > Identifiants > Créer > Clé API |
| **Copier la clé** | Elle commence par `AIza...` |
| **Remplacer dans** | 3 fichiers (AndroidManifest.xml, AppDelegate.swift, index.html) |
| **Tester** | `flutter run -d chrome` |

---

## ❓ BESOIN D'AIDE ?

Si vous ne savez pas comment obtenir une clé API :
1. Lire le fichier `GOOGLE_MAPS_SETUP.md` (guide détaillé)
2. Ou regarder cette vidéo : https://www.youtube.com/watch?v=example (tutoriel Google Maps API)

**Important :** Sans clé API valide, la carte ne fonctionnera jamais. C'est une obligation de Google Maps Platform.