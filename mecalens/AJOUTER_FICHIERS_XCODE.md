# 📋 Guide : Ajouter les Fichiers Maps dans Xcode

## ✅ Les fichiers sont créés ici :
```
/Users/mac01l04/Downloads/mecaLens1 2/mecalens/Views/
```

## 📝 Étapes pour les ajouter dans Xcode :

### Méthode 1 : Glisser-Déposer (Recommandée)

1. **Ouvrir Xcode**
2. **Ouvrir votre projet** `mecaLens1`
3. **Dans le navigateur de fichiers** (panneau de gauche), trouver le dossier `Views`
4. **Ouvrir Finder** et aller à :
   ```
   /Users/mac01l04/Downloads/mecaLens1 2/mecalens/Views/
   ```
5. **Sélectionner les 6 fichiers** suivants :
   - `MapsMainView.swift`
   - `SOSView.swift`
   - `MechanicsView.swift`
   - `MechanicsCallListView.swift`
   - `MechanicsMapView.swift`
   - `StationsMapView.swift`
6. **Glisser-déposer** ces fichiers dans le dossier `Views` dans Xcode
7. **Dans la fenêtre qui s'ouvre** :
   - ✅ Cocher "Copy items if needed" (si pas déjà coché)
   - ✅ Cocher votre target "mecaLens1"
   - ✅ Cliquer "Finish"

### Méthode 2 : Ajouter via le menu

1. **Clic droit** sur le dossier `Views` dans Xcode
2. **Sélectionner** "Add Files to 'mecaLens1'..."
3. **Naviguer** vers :
   ```
   /Users/mac01l04/Downloads/mecaLens1 2/mecalens/Views/
   ```
4. **Sélectionner les 6 fichiers** :
   - `MapsMainView.swift`
   - `SOSView.swift`
   - `MechanicsView.swift`
   - `MechanicsCallListView.swift`
   - `MechanicsMapView.swift`
   - `StationsMapView.swift`
5. **Options** :
   - ✅ Cocher "Copy items if needed"
   - ✅ Cocher "Create groups" (pas "Create folder references")
   - ✅ Cocher votre target "mecaLens1"
6. **Cliquer** "Add"

## ✅ Vérification

Après avoir ajouté les fichiers, vous devriez voir dans Xcode :
```
Views/
  ├── MapsMainView.swift ✅
  ├── SOSView.swift ✅
  ├── MechanicsView.swift ✅
  ├── MechanicsCallListView.swift ✅
  ├── MechanicsMapView.swift ✅
  └── StationsMapView.swift ✅
```

## 🔧 Si vous avez des erreurs de compilation

1. **Vérifier** que tous les fichiers sont bien dans le target "mecaLens1"
   - Sélectionner un fichier
   - Dans l'inspecteur de fichiers (panneau de droite)
   - Onglet "Target Membership"
   - Cocher "mecaLens1"

2. **Nettoyer le projet** :
   - Menu : Product → Clean Build Folder (⇧⌘K)

3. **Recompiler** :
   - Menu : Product → Build (⌘B)

## 📱 Tester

Une fois les fichiers ajoutés :
1. Compiler le projet (⌘B)
2. Lancer l'app
3. Cliquer sur le bouton "Maps" dans le Dashboard
4. Vous devriez voir l'interface avec les 3 boutons !

## ⚠️ Important : Permissions de Localisation

N'oubliez pas d'ajouter les permissions dans `Info.plist` (voir `MAPS_SETUP.md`)

