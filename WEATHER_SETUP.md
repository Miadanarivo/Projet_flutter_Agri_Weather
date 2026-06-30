# Configuration de la fonctionnalité Météo

## Intégration API OpenWeatherMap

### 1. Obtenir une clé API OpenWeatherMap

1. Rendez-vous sur [OpenWeatherMap](https://openweathermap.org/api)
2. Créez un compte gratuit
3. Générez une clé API dans votre tableau de bord
4. La clé gratuite permet 60 appels par minute et 1 000 000 appels par mois

### 2. Configurer la clé API

Ouvrez le fichier `lib/services/weather_service.dart` et remplacez la clé API factice :

```dart
static const String _apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
```

Par votre vraie clé :

```dart
static const String _apiKey = 'votre_cle_api_ici';
```

### 3. Fonctionnalités implémentées

#### ✅ Météo actuelle
- Température, ressenti, humidité, vent
- Description des conditions météo
- Icônes météo dynamiques
- Localisation (actuellement "Antananarivo" par défaut)

#### ✅ Prévisions 7 jours
- Températures min/max par jour
- Probabilité de précipitations
- Description des conditions
- Icônes météo pour chaque jour

#### ✅ Conseils agricoles automatiques
Le système génère automatiquement des conseils basés sur :
- **Température** : Chaleur excessive, température élevée, basse, ou idéale
- **Humidité** : Élevée (risque fongique) ou faible (air sec)
- **Vent** : Fort ou modéré
- **Précipitations** : Pluie prévue ou période sèche

Chaque conseil inclut :
- Un titre descriptif
- Un message d'action concret
- Un type (info, warning, success, danger)
- Une icône emoji

### 4. Structure des fichiers

```
lib/
├── models/
│   └── weather_data.dart          # Modèles de données météo
├── services/
│   └── weather_service.dart       # Service API et logique métier
├── screens/
│   └── weather_screen.dart        # Écran principal météo
└── home_screen.dart               # Intégration dans le dashboard
```

### 5. Utilisation

1. **Depuis le dashboard** : Cliquez sur la carte "Météo" dans la grille des modules
2. **Actualiser** : Utilisez le bouton d'actualisation dans l'AppBar
3. **Pull-to-refresh** : Tirez vers le bas pour actualiser les données

### 6. Personnalisation

#### Changer la localisation

Dans `lib/screens/weather_screen.dart`, ligne 37 :

```dart
const location = 'Antananarivo';
```

Remplacez par votre ville, par exemple :
```dart
const location = 'Paris';
const location = 'Dakar';
const location = 'Tananarive';
```

#### Ajuster les seuils des conseils

Dans `lib/services/weather_service.dart`, modifiez les conditions dans la méthode `getAgriculturalAdvice()` :

```dart
// Exemple : modifier le seuil de chaleur excessive
if (currentWeather.temperature > 35) {  // Changez 35 par votre valeur
```

### 7. Notes importantes

- **Clé API** : Ne commitez jamais votre clé API dans un dépôt public
- **Rate limiting** : La version gratuite d'OpenWeatherMap limite à 60 appels/minute
- **Cache** : Pour la production, implémentez un cache pour réduire les appels API
- **Localisation GPS** : Pour une version avancée, utilisez la géolocalisation de l'appareil

### 8. Dépannage

**Erreur "Impossible de charger les données météo"**
- Vérifiez que votre clé API est correctement configurée
- Vérifiez votre connexion internet
- Vérifiez que la localisation est valide

**Icônes météo ne s'affichent pas**
- Les icônes sont converties en emojis, pas d'image nécessaire
- Vérifiez la console pour les erreurs de parsing

**Conseils agricoles ne s'affichent pas**
- Vérifiez que les prévisions sont bien chargées
- Les conseils sont générés automatiquement selon les conditions

### 9. Améliorations futures possibles

- [ ] Géolocalisation automatique de l'utilisateur
- [ ] Sélection de multiple parcelles avec météo par parcelle
- [ ] Historique météo et tendances
- [ ] Alertes push pour conditions critiques
- [ ] Intégration avec les données des parcelles existantes
- [ ] Mode hors-ligne avec cache
- [ ] Graphiques d'évolution météo
- [ ] Export des prévisions en PDF

## Support

Pour toute question sur l'API OpenWeatherMap, consultez :
- Documentation : https://openweathermap.org/api
- Support : https://openweathermap.org/support