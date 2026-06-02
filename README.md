# Smart Energy Manager - Application Flutter

Cette application mobile est l'interface de pilotage intelligente pour votre système IoT de gestion énergétique.

## Fonctionnalités Clés
- **Supervision Multi-Site** : Basculez entre les modes Résidentiel, Agricole et Industriel.
- **Temps Réel** : Synchronisation avec Firebase pour afficher Tension, Courant, Puissance et Énergie.
- **Analyses Avancées** : Graphiques historiques et répartition de la consommation.
- **Intelligence Artificielle** : Score énergétique, prévisions sur 24h et détection d'anomalies.
- **Mode Éco** : Contrôle intelligent des relais pour optimiser la consommation.

## Installation
1. Assurez-vous d'avoir Flutter installé sur votre machine.
2. Clonez ce projet.
3. Exécutez `flutter pub get` pour installer les dépendances.
4. Configurez votre projet Firebase :
   - Ajoutez les fichiers `google-services.json` (Android) et `GoogleService-Info.plist` (iOS).
   - Activez Firebase Auth, Firestore et Realtime Database.
5. Lancez l'application avec `flutter run`.

## Structure du Projet
- `lib/models` : Modèles de données (Energy, Site).
- `lib/services` : Services Firebase et API.
- `lib/viewmodels` : Logique métier (Provider).
- `lib/views` : Écrans et widgets UI.
