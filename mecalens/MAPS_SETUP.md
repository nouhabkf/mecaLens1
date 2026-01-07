# Configuration Maps - Permissions de Localisation

## ✅ Fichiers Créés

Tous les fichiers suivants ont été créés dans le dossier `Views/` :

1. **MapsMainView.swift** - Vue principale avec 3 boutons (SOS, Mécaniciens, Stations)
2. **SOSView.swift** - Liste des numéros SOS
3. **MechanicsView.swift** - Vue avec 2 options (Appeler / Aller vers)
4. **MechanicsCallListView.swift** - Liste des numéros de mécaniciens
5. **MechanicsMapView.swift** - Carte avec mécaniciens proches
6. **StationsMapView.swift** - Carte avec stations proches

## ⚠️ Configuration Requise dans Xcode

### 1. Ajouter les Permissions de Localisation

Dans Xcode, vous devez ajouter les permissions de localisation :

1. **Ouvrir Xcode**
2. **Sélectionner le projet** dans le navigateur
3. **Sélectionner le target** "mecaLens1"
4. **Onglet "Info"** (ou "Signing & Capabilities")
5. **Dans "Custom iOS Target Properties"**, ajouter :

#### Pour iOS 13+ (Info.plist) :
Ajoutez ces clés dans votre `Info.plist` :

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Nous avons besoin de votre localisation pour vous montrer les mécaniciens et stations proches de vous.</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>Nous avons besoin de votre localisation pour vous montrer les mécaniciens et stations proches de vous.</string>
```

#### Ou directement dans Xcode :
1. Clic droit sur `Info.plist` → "Open As" → "Source Code"
2. Ajouter les clés ci-dessus

### 2. Ajouter MapKit Framework

MapKit est déjà importé dans les fichiers, mais vérifiez que :
- Le framework MapKit est disponible (inclus par défaut dans iOS)
- CoreLocation est disponible (inclus par défaut dans iOS)

## 🎨 Fonctionnalités

### ✅ MapsMainView
- 3 boutons avec design moderne
- Gradients personnalisés pour chaque bouton
- Animations au clic

### ✅ SOSView
- Liste des numéros d'urgence
- Clic direct pour appeler (ouvre l'app Appels iPhone)
- Design avec icônes colorées

### ✅ MechanicsView
- 2 options : Appeler ou Aller vers
- Navigation vers les vues appropriées

### ✅ MechanicsCallListView
- Liste de mécaniciens avec numéros
- Clic pour appeler directement
- Affichage de l'adresse et du rating

### ✅ MechanicsMapView
- Carte interactive avec MapKit
- Demande de permission de localisation
- Affichage des mécaniciens proches avec épingles
- Bouton pour centrer sur la localisation

### ✅ StationsMapView
- Carte interactive avec MapKit
- Demande de permission de localisation
- Affichage des stations (Agil, Ola, Total, Shell, Africquia) avec épingles colorées
- Bouton pour centrer sur la localisation

## 📱 Utilisation

1. **Accéder à Maps** : Cliquer sur le bouton "Maps" dans le Dashboard
2. **SOS** : Cliquer sur "SOS" → Voir la liste → Cliquer sur un numéro pour appeler
3. **Mécaniciens** :
   - Option 1 : "Appeler un Mécanicien" → Liste → Cliquer pour appeler
   - Option 2 : "Aller vers Mécanicien Proche" → Autoriser localisation → Voir sur la carte
4. **Stations** : Cliquer sur "Stations Proches" → Autoriser localisation → Voir sur la carte

## 🔧 Personnalisation

### Modifier les Mécaniciens
Dans `MechanicsCallListView.swift`, modifiez le tableau `mechanics` :
```swift
let mechanics: [Mechanic] = [
    Mechanic(name: "Votre Mécanicien", number: "+212 6 XX XX XX XX", address: "Ville", rating: 4.5),
    // Ajoutez plus de mécaniciens
]
```

### Modifier les Stations
Dans `StationsMapView.swift`, modifiez le tableau `stations` :
```swift
let stations: [StationLocation] = [
    StationLocation(
        name: "Nom Station",
        brand: "Marque",
        coordinate: CLLocationCoordinate2D(latitude: XX.XXXX, longitude: XX.XXXX),
        address: "Adresse"
    ),
    // Ajoutez plus de stations
]
```

### Modifier les Mécaniciens sur la Carte
Dans `MechanicsMapView.swift`, modifiez le tableau `mechanics` avec les vraies coordonnées.

## 🚀 Test

1. Compiler le projet (⌘B)
2. Lancer sur simulateur ou appareil
3. Tester chaque fonctionnalité
4. Vérifier que les permissions de localisation sont demandées correctement

## 📝 Notes

- Les coordonnées par défaut sont pour Casablanca (33.5731, -7.5898)
- Remplacez-les par les vraies coordonnées de vos mécaniciens/stations
- Pour obtenir les vraies coordonnées, utilisez Google Maps ou Apple Maps

