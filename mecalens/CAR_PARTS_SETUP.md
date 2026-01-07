# Configuration du Dossier carParts pour Bibliotheque

## ✅ Structure des Dossiers

Le dossier `carParts/pieces/` est déjà configuré dans le code et se trouve à :
```
/mecalens/carParts/pieces/
```

## 📁 Organisation des Images

Les images doivent être organisées comme suit :
```
carParts/
└── pieces/
    ├── moteur/
    │   ├── alternateur/
    │   │   ├── alternateurgeneral.webp
    │   │   └── altpeugeot206.webp
    │   └── moteurs/
    ├── systeme electrique/
    │   ├── batterie/
    │   └── bobine d'allumage/
    ├── filtres/
    ├── radiateur/
    └── ...
```

## 🔧 Configuration dans le Code

### LibraryService.swift
Le service cherche les images dans plusieurs emplacements :
1. **Bundle de l'app** : `carParts/pieces/` (après ajout dans Xcode)
2. **Documents** : `Documents/carParts/pieces/` (pour images ajoutées par l'utilisateur)
3. **Projet** : Chemin du projet pendant le développement
4. **Workspace** : Chemin absolu du workspace

### Chemins dans carparts.json
Les chemins dans le JSON doivent être relatifs à `carParts/pieces/` :
```json
{
  "images": [
    "moteur/alternateur/alternateurgeneral.webp",
    "systeme electrique/batterie/AGM (Absorbent Glass Mat)/téléchargement (1).jpeg"
  ]
}
```

## ⚠️ Action Requise dans Xcode

Pour que les images soient incluses dans l'application :

1. **Ouvrir Xcode**
2. **Clic droit sur le projet** dans le navigateur
3. **"Add Files to [Project Name]..."**
4. **Sélectionner le dossier `carParts`**
5. **Options importantes :**
   - ✅ **"Create folder references"** (icône bleue de dossier)
   - ✅ **"Copy items if needed"** (si pas déjà dans le projet)
   - ✅ **Cocher votre target** (mecaLens1)
6. **Cliquer "Add"**

## ✅ Vérification

Le code est déjà configuré pour :
- ✅ Chercher les images dans `carParts/pieces/`
- ✅ Gérer les chemins avec espaces et caractères spéciaux
- ✅ Normaliser les chemins (backslashes/slashes)
- ✅ Chercher dans plusieurs emplacements (bundle, Documents, projet)

## 🚀 Test

Après avoir ajouté le dossier dans Xcode, les images devraient s'afficher automatiquement dans BibliothequeView.

