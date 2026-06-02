# Conception Technique : Smart Energy Manager

## 1. Architecture de l'Application
L'application suivra une architecture **MVVM** (Model-View-ViewModel) pour assurer la maintenabilité et l'évolutivité.

### Structure des Dossiers
- `lib/`
  - `models/` : Définition des objets (EnergyData, Site, User, Alert).
  - `services/` : Interaction avec Firebase (Auth, Firestore, Realtime DB, Cloud Messaging).
  - `viewmodels/` : Logique métier et gestion d'état.
  - `views/` : Interfaces utilisateur (Screens, Widgets).
  - `utils/` : Constantes, thèmes, et fonctions utilitaires.

## 2. Modèles de Données
### Site
- `id`: String
- `name`: String
- `type`: Enum (Home, Agriculture, Industry)
- `location`: String

### EnergyData
- `timestamp`: DateTime
- `voltage`: Double (V)
- `current`: Double (A)
- `power`: Double (W)
- `energy`: Double (kWh)

## 3. Intégration Firebase
- **Firestore** : Stockage des profils utilisateurs, configurations des sites et historiques.
- **Realtime Database** : Données instantanées provenant des ESP32.
- **Firebase Auth** : Gestion des comptes utilisateurs.
- **Cloud Functions** : Calculs IA/ML (prédictions) et détection d'anomalies.
- **Cloud Messaging** : Notifications push.

## 4. Fonctionnalités IA
- **Prédiction** : Utilisation d'un modèle de régression (simulé pour cette démo) pour les 24h à venir.
- **Anomalies** : Détection de seuils critiques basés sur l'historique.
