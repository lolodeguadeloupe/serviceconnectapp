# ServiceConnect

**Plateforme mobile de mise en relation entre prestataires et clients**

Une application Flutter moderne qui connecte les clients cherchant des services avec des prestataires qualifiés.

## 🚀 Fonctionnalités

### Pour les clients
- ✅ Recherche et découverte de services
- ✅ Filtrage par catégorie, prix et localisation
- ✅ Réservation de services en ligne
- ✅ Système de paiement intégré
- ✅ Chat avec les prestataires
- ✅ Système d'avis et notation

### Pour les prestataires
- ✅ Création et gestion de profil professionnel
- ✅ Ajout et gestion de services
- ✅ Gestion des réservations
- ✅ Chat client
- ✅ Tableau de bord analytics

## 🏗️ Architecture

### Structure du projet
```
lib/
├── core/                    # Configuration et services core
│   ├── constants/          # Constantes globales
│   ├── routes/             # Configuration des routes
│   ├── services/           # Services globaux
│   ├── theme/              # Thème de l'application
│   └── utils/              # Utilitaires
├── features/                # Fonctionnalités métier
│   ├── auth/               # Authentification
│   ├── booking/            # Réservations
│   ├── chat/               # Messagerie
│   ├── home/               # Écran d'accueil
│   ├── payment/            # Paiements
│   ├── profile/            # Profils utilisateur
│   └── search/             # Recherche de services
└── shared/                  # Éléments partagés
    ├── models/             # Modèles de données
    ├── providers/          # State management
    └── widgets/            # Widgets réutilisables
```

### Technologies utilisées
- **Framework**: Flutter 3.10+
- **State Management**: Provider
- **Navigation**: GoRouter
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Cartes**: Google Maps
- **Paiements**: Stripe/PayPal
- **Architecture**: Clean Architecture + Feature-first

## 📦 Installation

### Prérequis
- Flutter SDK 3.10.0 ou supérieur
- Dart SDK 3.0.0 ou supérieur
- Android Studio / VS Code
- Compte Firebase
- Clés API Google Maps

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <repository-url>
cd service_connect_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configuration Firebase**
- Créer un projet Firebase
- Activer Authentication, Firestore et Storage
- Télécharger `google-services.json` (Android) et `GoogleService-Info.plist` (iOS)
- Placer les fichiers dans les dossiers appropriés

4. **Configuration des clés API**
- Créer un fichier `.env` à la racine
- Ajouter vos clés API :
```env
GOOGLE_MAPS_API_KEY=your_google_maps_key
STRIPE_PUBLISHABLE_KEY=your_stripe_key
```

5. **Lancer l'application**
```bash
flutter run
```

## 🎯 Modèles de données

### UserModel
- Gestion des utilisateurs (clients et prestataires)
- Authentification et profils
- Types d'utilisateur différenciés

### ServiceModel
- Définition des services offerts
- Catégorisation et tarification
- Géolocalisation et disponibilité

### BookingModel
- Gestion des réservations
- Statuts et workflow de validation
- Intégration paiement

### ReviewModel
- Système d'avis et notation
- Modération et vérification
- Historique des évaluations

## 🎨 Design System

### Thème
- Material Design 3
- Thème clair et sombre
- Couleurs cohérentes et accessibles
- Composants réutilisables

### Navigation
- Navigation par onglets pour l'écran principal
- Navigation par pile pour les écrans détail
- GoRouter pour une navigation déclarative

## 🧪 Tests

### Lancer les tests
```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter test integration_test/

# Analyse du code
flutter analyze
```

### Structure des tests
- Tests unitaires pour la logique métier
- Tests de widgets pour l'UI
- Tests d'intégration pour les workflows

## 🚀 Déploiement

### Android
```bash
flutter build apk --release
# ou
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🔧 Configuration avancée

### Firebase Rules
Configuration des règles de sécurité Firestore pour protéger les données utilisateur.

### Push Notifications
Integration avec Firebase Cloud Messaging pour les notifications en temps réel.

### Analytics
Suivi des métriques utilisateur avec Firebase Analytics.

## 📋 Roadmap

### Phase 1 ✅ (Terminée)
- [x] Configuration du projet et architecture
- [x] Authentification et profils utilisateur
- [x] Navigation et écrans de base
- [x] Modèles de données et state management

### Phase 2 🚧 (En cours)
- [ ] Système de recherche avancée
- [ ] Interface de réservation complète
- [ ] Intégration des cartes et géolocalisation
- [ ] Chat en temps réel

### Phase 3 📅 (À venir)
- [ ] Système de paiement complet
- [ ] Notifications push
- [ ] Dashboard analytics
- [ ] Tests automatisés complets

### Phase 4 🔮 (Futur)
- [ ] Mode hors ligne
- [ ] Optimisations performance
- [ ] Accessibilité avancée
- [ ] Support multi-langues

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/nouvelle-fonctionnalite`)
3. Commit les changements (`git commit -am 'Ajout nouvelle fonctionnalité'`)
4. Push vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Créer une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 📞 Support

Pour toute question ou problème :
- Créer une issue sur GitHub
- Contacter l'équipe de développement

---

**ServiceConnect** - Simplifier la mise en relation entre prestataires et clients 🤝
