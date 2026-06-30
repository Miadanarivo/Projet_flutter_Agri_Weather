# 🗺️ Carte Interactive - Solution OpenStreetMap

## ✅ Problème résolu !

L'erreur `Cannot read properties of undefined (reading 'maps')` est **résolue** en passant de Google Maps à **OpenStreetMap** (gratuit, pas de clé API requise).

---

## 📦 Nouvelle stack technique

| Package | Version | Usage |
|---------|---------|-------|
| `flutter_map` | ^6.1.0 | Widget de carte OpenStreetMap |
| `latlong2` | ^0.9.0 | Gestion des coordonnées géographiques |
| `geolocator` | ^10.1.0 | Géolocalisation |
| `permission_handler` | ^11.3.1 | Permissions |

**Avantage :** Fonctionne immédiatement sans configuration de clé API !

---

## 🚀 Lancer l'application

```bash
# Web
flutter run -d chrome

# Android
flutter run -d emulator-5554

# iOS (macOS uniquement)
flutter run -d iPhone
```

---

## ✨ Fonctionnalités implémentées

### 1. **Carte interactive OpenStreetMap**
- Affichage de la carte avec tuiles OpenStreetMap
- Pas de clé API nécessaire
- Fonctionne sur Web, Android et iOS

### 2. **Géolocalisation**
- Détection automatique de la position sur mobile
- Centrage de la carte sur l'utilisateur
- Bouton "Ma position" pour recentrer

### 3. **Marqueurs de parcelles**
- 3 parcelles exemple préconfigurées :
  - Parcelle Nord - Blé (36.8065, 10.1815)
  - Parcelle Sud - Oliviers (36.8000, 10.1850)
  - Parcelle Est - Tomates (36.8080, 10.1900)
- Marqueur bleu pour la position utilisateur
- Marqueurs verts pour les parcelles

### 4. **Légende interactive**
- Affichage en bas de carte
- Liste des parcelles avec cultures
- Design moderne avec ombres

### 5. **Informations de parcelle**
- Clic sur un marqueur → affiche les détails
- Dialogue avec nom, culture et coordonnées
- Bouton "Voir sur la carte" pour zoomer

### 6. **Gestion des erreurs**
- États de chargement
- Messages d'erreur clairs
- Bouton de réessai
- Gestion des permissions refusées

---

## 📁 Fichiers modifiés

### Ajoutés
- `lib/screens/map_screen.dart` - Écran de carte complet
- `CARTE_OPENCAGE.md` - Cette documentation

### Modifiés
- `pubspec.yaml` - Ajout des dépendances flutter_map, latlong2
- `lib/screens/home_screen.dart` - Navigation vers la carte
- `web/index.html` - Suppression du script Google Maps
- `android/app/src/main/AndroidManifest.xml` - Suppression clé API Google
- `ios/Runner/AppDelegate.swift` - Suppression clé API Google
- `ios/Runner/Info.plist` - Permissions conservées (OK)

### Créés précédemment (pour référence)
- `GOOGLE_MAPS_SETUP.md` - Guide Google Maps (si vous voulez l'utiliser plus tard)
- `INSTRUCTIONS_CLE_API.md` - Instructions clé API (si vous voulez l'utiliser plus tard)

---

## 🎨 Design

- **Couleurs cohérentes** avec le thème AgriWeather
- **Marqueurs personnalisés** (icônes Material Design)
- **Légende élégante** avec ombres et coins arrondis
- **Responsive** - s'adapte à toutes les tailles d'écran

---

## 🔧 Personnalisation

### Changer les coordonnées des parcelles

Dans `lib/screens/map_screen.dart`, modifier la liste `_parcels` :

```dart
final List<Map<String, dynamic>> _parcels = [
  {
    'id': 1,
    'name': 'Ma Parcelle',
    'lat': 36.8065,  // Latitude
    'lng': 10.1815,  // Longitude
    'crop': 'Blé',
  },
  // Ajouter d'autres parcelles...
];
```

### Changer la position par défaut

```dart
initialCenter: const LatLng(36.8065, 10.1815), // Tunisie par défaut
```

### Changer le niveau de zoom initial

```dart
initialZoom: 14, // 1 = monde, 20 = bâtiments
```

---

## 📱 Plateformes supportées

| Plateforme | Statut | Notes |
|------------|--------|-------|
| **Web** | ✅ Fonctionnel | OpenStreetMap via HTTPS |
| **Android** | ✅ Fonctionnel | Géolocalisation activée |
| **iOS** | ✅ Fonctionnel | Géolocalisation activée |
| **Windows** | ✅ Fonctionnel | Pas de géolocalisation |

---

## 🆚 OpenStreetMap vs Google Maps

| Critère | OpenStreetMap | Google Maps |
|---------|---------------|-------------|
| **Clé API** | ❌ Non requise | ✅ Requise |
| **Coût** | 🆓 Gratuit | 💰 200$/mois gratuit |
| **Qualité** | ✅ Bonne | ✅ Excellente |
| **Installation** | ✅ Immédiate | ⚠️ Configuration requise |
| **Personnalisation** | ✅ Libre | ⚠️ Limité |

**Recommandation :** Utiliser OpenStreetMap pour développement et tests. Passer à Google Maps en production si besoin de qualité supérieure.

---

## 🐛 Dépannage

### La carte ne s'affiche pas
- Vérifier la connexion internet (OpenStreetMap nécessite internet)
- Vérifier la console développeur (F12) pour les erreurs

### Géolocalisation ne fonctionne pas
- Vérifier les permissions de localisation dans les paramètres
- Sur web : la géolocalisation nécessite HTTPS (sauf localhost)

### Marqueurs ne s'affichent pas
- Vérifier les coordonnées (latitude/longitude valides)
- Vérifier la console pour les erreurs

---

## 📚 Ressources

- **flutter_map** : https://github.com/fleaflet/flutter_map
- **OpenStreetMap** : https://www.openstreetmap.org/
- **Documentation** : https://docs.flutter.dev/development/packages-and-plugins/using-packages

---

## ✨ Prochaines étapes possibles

1. **Connecter aux données réelles** : Remplacer les parcelles exemple par des données depuis votre backend
2. **Ajouter des formes** : Polygones pour délimiter les parcelles
3. **Ajouter des filtres** : Filtrer par type de culture
4. **Mode satellite** : Ajouter une couche satellite (nécessite clé API)
5. **Calcul de distance** : Mesurer les distances entre parcelles
6. **Partage** : Partager la position d'une parcelle

---

**La carte est maintenant fonctionnelle immédiatement !** 🎉