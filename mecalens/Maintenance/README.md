# Module Carnet d'Entretien

## Structure des fichiers

### Models
- `Vehicle.swift` - Modèle de véhicule
- `MaintenancePlan.swift` - Plan d'entretien personnalisé
- `MaintenanceTask.swift` - Tâche d'entretien (déjà dans Vehicle.swift)

### Services
- `MaintenanceEngine.swift` - Génération de plans d'entretien
- `NotificationManager.swift` - Gestion des rappels
- `PDFExporter.swift` - Export PDF du carnet
- `MaintenancePersistence.swift` - Persistance JSON

### ViewModels
- `MaintenanceViewModel.swift` - ViewModel principal (MVVM)

### Views
- `MaintenanceHomeView.swift` - Vue principale
- `AddVehicleView.swift` - Ajout de véhicule
- `VehicleDetailView.swift` - Détail véhicule avec timeline
- `TaskDetailView.swift` - Détail tâche avec checklist
- `MaintenanceHistoryView.swift` - Historique des interventions

### Mocks
- `MockDataProvider.swift` - Données de test

## Intégration

1. Ajouter les fichiers au projet Xcode
2. Importer dans `DashboardView` ou créer un onglet dédié
3. Utiliser `MaintenanceHomeView()` avec les environment objects

## Fonctionnalités

✅ Ajout de véhicules avec photo
✅ Génération automatique de plans d'entretien
✅ Rappels par date ou kilométrage
✅ Checklist pour chaque tâche
✅ Historique avec photos
✅ Export PDF

