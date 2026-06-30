# Configuration Google Maps

## Étapes pour configurer Google Maps

### 1. Obtenir une clé API Google Maps

1. Allez sur [Google Cloud Console](https://console.cloud.google.com/)
2. Créez un nouveau projet ou sélectionnez un projet existant
3. Activez les APIs suivantes :
   - **Maps SDK for Android**
   - **Maps SDK for iOS** (si vous développez pour iOS)
   - **Geolocation API** (optionnel, pour le GPS)

4. Créez des identifiants (Credentials) :
   - Clé API (API Key)
   - Restreignez la clé à votre application (recommandé)

### 2. Configuration Android

1. Ouvrez le fichier `android/app/src/main/AndroidManifest.xml`
2. Remplacez `YOUR_GOOGLE_MAPS_API_KEY` par votre clé API :

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="VOTRE_CLÉ_API_ICI"/>
```

### 3. Configuration iOS (si applicable)

1. Ouvrez le fichier `ios/Runner/AppDelegate.swift`
2. Ajoutez votre clé API :

```swift
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("VOTRE_CLÉ_API_ICI")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

3. Ouvrez `ios/Runner/Info.plist` et ajoutez :

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Cette application a besoin d'accéder à votre position pour afficher les parcelles sur la carte.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>Cette application a besoin d'accéder à votre position pour afficher les parcelles sur la carte.</string>
```

### 4. Permissions Android

Les permissions suivantes sont déjà configurées dans `AndroidManifest.xml` :
- `ACCESS_FINE_LOCATION` - Pour la localisation GPS précise
- `ACCESS_COARSE_LOCATION` - Pour la localisation approximative
- `INTERNET` - Pour charger les cartes

## Fonctionnalités implémentées

### Gestion des parcelles (CRUD complet)

✅ **Créer** : Ajoutez une nouvelle parcelle avec toutes ses informations
✅ **Lire** : Visualisez la liste de toutes vos parcelles
✅ **Modifier** : Modifiez les informations d'une parcelle existante
✅ **Supprimer** : Supprimez une parcelle (via le service)

### Carte Google Maps

✅ **Affichage des parcelles** : Les parcelles avec coordonnées GPS sont affichées sur la carte
✅ **Sélection d'emplacement** : Sélectionnez un emplacement sur la carte pour une nouvelle parcelle
✅ **GPS automatique** : Récupérez automatiquement votre position actuelle
✅ **Navigation** : Bouton "Ma position" pour recentrer la carte sur votre position

### Interface utilisateur

- **Liste des parcelles** avec recherche et filtres
- **Détails d'une parcelle** avec toutes les informations
- **Carte interactive** avec marqueurs pour chaque parcelle
- **Formulaire d'ajout/modification** avec sélection GPS

## Structure des fichiers

```
lib/
├── models/
│   └── parcel.dart                 # Modèle de données Parcelle
├── services/
│   └── parcel_service.dart         # Service de gestion des parcelles (CRUD)
├── screens/
│   ├── parcels_screen.dart         # Liste des parcelles
│   ├── add_parcel_screen.dart      # Ajout/Modification de parcelle
│   └── map_screen.dart             # Carte Google Maps
└── main.dart                       # Point d'entrée de l'application
```

## Utilisation

### Ajouter une parcelle

1. Depuis l'écran d'accueil, cliquez sur "Parcelles"
2. Cliquez sur le bouton "Nouvelle parcelle"
3. Remplissez les informations :
   - Nom, superficie, type de culture, localisation
   - Dates de semis et de récolte
   - **Coordonnées GPS** :
     - Cliquez sur le bouton GPS pour utiliser votre position actuelle
     - OU cliquez sur le bouton carte pour sélectionner manuellement
4. Cliquez sur "Enregistrer"

### Voir les parcelles sur la carte

1. Depuis l'écran d'accueil, cliquez sur "Carte"
2. Toutes les parcelles avec coordonnées GPS s'affichent
3. Cliquez sur un marqueur pour voir les détails
4. Utilisez le bouton "Ma position" pour vous recentrer

### Modifier une parcelle

1. Depuis la liste des parcelles, cliquez sur une parcelle
2. Cliquez sur "Modifier"
3. Modifiez les informations
4. Cliquez sur "Enregistrer"

## Notes importantes

- Les données sont stockées localement sur l'appareil (SharedPreferences)
- Pour une application de production, remplacez le stockage local par une API backend
- La clé API Google Maps doit être sécurisée (ne la commitez pas dans Git)
- Pensez à demander les permissions de localisation à l'utilisateur

## Dépannage

### La carte ne s'affiche pas

1. Vérifiez que la clé API est correctement configurée
2. Vérifiez que les APIs Google Maps sont activées dans Google Cloud Console
3. Vérifiez que les permissions de localisation sont accordées
4. Redémarrez l'application après avoir modifié le AndroidManifest.xml

### Le GPS ne fonctionne pas

1. Vérifiez que les permissions de localisation sont accordées
2. Vérifiez que le GPS est activé sur l'appareil
3. Testez sur un appareil réel (le simulateur peut ne pas avoir de GPS)

## Améliorations futures possibles

- [ ] Intégration avec une API backend pour la synchronisation des données
- [ ] Ajout de photos des parcelles
- [ ] Calcul de surface par traçage sur la carte
- [ ] Export des données en PDF/Excel
- [ ] Historique des modifications
- [ ] Notifications pour les tâches agricoles
- [ ] Mode hors-ligne complet