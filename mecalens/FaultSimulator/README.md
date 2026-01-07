# Module Simulateur d'Avarie

## Structure des fichiers

### Models
- `Fault.swift` - Symptômes, causes, diagnostics

### Services
- `FaultEngine.swift` - Moteur d'analyse des pannes
- `FaultPersistence.swift` - Persistance JSON

### ViewModels
- `FaultSimulatorViewModel.swift` - ViewModel principal (MVVM)

### Views
- `FaultSimulatorView.swift` - Vue principale
- `FaultContextView.swift` - Saisie du contexte
- `DiagnosisDetailView.swift` - Détail du diagnostic

### Components
- `MiniAnimationView.swift` - Animations explicatives

## Intégration

1. Ajouter les fichiers au projet Xcode
2. Importer dans `DashboardView` ou créer un onglet dédié
3. Utiliser `FaultSimulatorView()` avec les environment objects

## Fonctionnalités

✅ Sélection de symptômes
✅ Analyse intelligente avec probabilités
✅ Animations explicatives
✅ Étapes de diagnostic
✅ Actions court/long terme
✅ Historique et feedback
✅ 12+ scénarios prédéfinis

