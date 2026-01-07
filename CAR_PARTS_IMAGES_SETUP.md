# 📸 Configuration des Images Car Parts pour la Bibliothèque

## ✅ Emplacement du Dossier

Le dossier `carParts/pieces/` doit être placé ici :
```
mecalens/carParts/pieces/
```

**✅ BONNE NOUVELLE :** Le dossier est déjà au bon endroit ! 

## 📁 Structure Actuelle

Votre dossier est déjà organisé comme ceci :
```
mecalens/carParts/pieces/
├── moteur/
│   └── alternateur/
│       ├── alternateurgeneral.webp
│       └── altpeugeot206.webp
├── systeme electrique/
│   ├── batterie/
│   │   └── AGM (Absorbent Glass Mat)/
│   │       └── téléchargement.jpeg
│   └── bobine d'allumage/
├── radiateur/
│   ├── radiateur en aluminium/
│   ├── radiateur en cuivre/
│   └── radiateur en plastique/
├── filtres/
├── turbo/
└── ... (autres catégories)
```

## 🔧 Étapes pour Inclure dans Xcode

### Option 1 : Via Xcode (Recommandé)

1. **Ouvrez Xcode**
2. **Dans le navigateur de projet**, faites un clic droit sur le dossier `mecalens`
3. Sélectionnez **"Add Files to mecaLens1..."**
4. Naviguez vers `mecalens/carParts`
5. **IMPORTANT** : Cochez les options suivantes :
   - ✅ **"Copy items if needed"** (si pas déjà coché)
   - ✅ **"Create groups"** (pas "Create folder references")
   - ✅ Sélectionnez le target **"mecaLens1"**
6. Cliquez sur **"Add"**

7. **Vérifiez dans Build Phases** :
   - Allez dans **Target > mecaLens1 > Build Phases**
   - Ouvrez **"Copy Bundle Resources"**
   - Vérifiez que `carParts` est dans la liste
   - Si ce n'est pas le cas, cliquez sur **"+"** et ajoutez `carParts`

### Option 2 : Vérification Automatique

Le code cherche déjà les images dans plusieurs emplacements :
1. ✅ Dossier du projet (pour développement)
2. ✅ Bundle de l'application (après ajout dans Xcode)
3. ✅ Dossier Documents (pour images ajoutées dynamiquement)

## 📋 Vérification

### 1. Vérifier que les chemins dans JSON sont corrects

Les chemins dans `carparts.json` doivent être relatifs à `carParts/pieces/` :

```json
{
  "images": [
    "moteur/alternateur/alternateurgeneral.webp",
    "systeme electrique/batterie/AGM (Absorbent Glass Mat)/téléchargement.jpeg"
  ]
}
```

✅ **Votre JSON est déjà correct !**

### 2. Tester dans l'Application

1. Lancez l'application
2. Allez dans la **Bibliothèque**
3. Les images devraient s'afficher automatiquement
4. Vérifiez les logs dans la console Xcode pour voir où les images sont trouvées

## 🎯 Fonctionnalités

Une fois configuré, vous aurez :
- ✅ **Images affichées** dans chaque carte de pièce
- ✅ **Carousel d'images** dans la vue de détail
- ✅ **Organisation par catégories** automatique
- ✅ **Recherche** dans les noms et descriptions

## 🐛 Dépannage

### Si les images ne s'affichent pas :

1. **Vérifiez les logs** dans la console Xcode :
   - Cherchez les messages `✅ Image trouvée` ou `❌ Image non trouvée`
   - Cela vous dira où le code cherche les images

2. **Vérifiez que le dossier est dans le bundle** :
   - Build Phases > Copy Bundle Resources
   - Le dossier `carParts` doit être présent

3. **Vérifiez les chemins dans JSON** :
   - Les chemins doivent correspondre exactement à la structure des dossiers
   - Attention aux espaces dans les noms de dossiers

4. **Testez avec un chemin absolu** :
   - Le code cherche aussi dans le projet (pour développement)
   - Cela devrait fonctionner même sans bundle

## 📝 Notes Importantes

- Les images sont organisées **automatiquement par catégorie** depuis le JSON
- Chaque pièce affiche sa **première image** comme image principale
- Le **carousel** dans la vue de détail montre toutes les images de la pièce
- Les images sont chargées de manière **optimisée** (fichiers locaux vs URLs)

