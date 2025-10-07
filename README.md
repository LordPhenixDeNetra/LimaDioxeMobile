# 🧾 Lima Dioxe

**Application mobile de gestion et de suivi de cotisations collectives**

Lima Dioxe est une application Flutter moderne qui permet à un groupe de personnes (amis, collègues, membres d'une association) de créer, gérer et suivre facilement des cotisations collectives. Chaque participant peut verser le montant de son choix, et l'application calcule automatiquement le total collecté, la part individuelle en pourcentage, et maintient un historique complet des versements.

## ✨ Fonctionnalités

### 🎯 Fonctionnalités principales
- **Création de cotisations** : Définir un nom, un objectif financier et une date limite
- **Gestion des participants** : Ajouter et gérer les membres de chaque cotisation
- **Enregistrement des versements** : Suivre les paiements avec différents moyens (Wave, OM, espèces)
- **Calculs automatiques** : Total collecté, contributions individuelles et pourcentages
- **Statistiques avancées** : Graphiques de progression, classements et analyses détaillées

### 📊 Tableaux de bord
- **Vue d'ensemble** : Liste de toutes les cotisations avec leur statut
- **Détails des cotisations** : Participants, montants, pourcentages et graphiques
- **Profils des participants** : Historique complet des versements
- **Statistiques** : Graphiques de répartition, évolution mensuelle et moyens de paiement

### 🎨 Interface utilisateur
- Design moderne et intuitif
- Mode sombre/clair
- Navigation fluide avec onglets
- Graphiques interactifs avec FL Chart
- Typographie Google Fonts

## 🛠️ Technologies utilisées

- **Framework** : Flutter (Dart)
- **Base de données** : SQLite avec sqflite
- **Gestion d'état** : Provider
- **Interface** : Material Design 3
- **Graphiques** : FL Chart
- **Icônes** : Phosphor Flutter
- **Typographie** : Google Fonts

## 📱 Plateformes supportées

- ✅ Android
- ✅ iOS  
- ✅ Windows
- ✅ Web
- ✅ macOS
- ✅ Linux

## 🚀 Installation

### Prérequis
- Flutter SDK (>=3.6.0)
- Dart SDK
- Android Studio / VS Code
- Git

### Étapes d'installation

1. **Cloner le repository**
   ```bash
   git clone https://github.com/votre-username/lima_dioxe.git
   cd lima_dioxe
   ```

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Lancer l'application**
   ```bash
   # Pour Android/iOS
   flutter run
   
   # Pour Windows
   flutter run -d windows
   
   # Pour Web
   flutter run -d chrome
   ```

## 📖 Utilisation

### Créer une nouvelle cotisation
1. Appuyez sur le bouton "+" sur l'écran d'accueil
2. Remplissez le nom, l'objectif financier et la date limite
3. Ajoutez les participants
4. Commencez à enregistrer les versements

### Ajouter un versement
1. Sélectionnez une cotisation
2. Choisissez le participant
3. Saisissez le montant et le moyen de paiement
4. Ajoutez un commentaire si nécessaire

### Consulter les statistiques
1. Ouvrez une cotisation
2. Naviguez vers l'onglet "Statistiques"
3. Explorez les graphiques et métriques disponibles

## 🏗️ Architecture du projet

```
lib/
├── main.dart                    # Point d'entrée de l'application
├── constants/                   # Constantes et thèmes
│   ├── app_colors.dart
│   └── app_theme.dart
├── models/                      # Modèles de données
│   ├── cotisation.dart
│   ├── participant.dart
│   └── versement.dart
├── providers/                   # Gestion d'état
│   ├── cotisation_provider.dart
│   └── theme_provider.dart
├── screens/                     # Écrans de l'application
│   ├── home_screen.dart
│   ├── cotisation_detail_screen.dart
│   ├── create_cotisation_screen.dart
│   ├── add_versement_screen.dart
│   └── participant_detail_screen.dart
├── services/                    # Services et logique métier
│   └── database_service.dart
├── widgets/                     # Composants réutilisables
│   ├── cotisation_card.dart
│   ├── empty_state_widget.dart
│   ├── loading_widget.dart
│   └── statistics_widgets.dart
└── utils/                       # Utilitaires
```

## 🗄️ Base de données

L'application utilise SQLite avec les tables suivantes :

- **cotisations** : Informations sur les projets de collecte
- **participants** : Membres liés à chaque cotisation  
- **versements** : Historique des paiements individuels

Relations : `Cotisation (1:N) Participant (1:N) Versement`

## 🎨 Captures d'écran

*[Les captures d'écran seront ajoutées ici]*

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. Fork le projet
2. Créez une branche pour votre fonctionnalité (`git checkout -b feature/AmazingFeature`)
3. Committez vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 👥 Équipe

- **Développeur principal** : Moussa THIOR
- **Design UI/UX** : Moussa THIOR

## 🔮 Roadmap

### Version 2.0 (À venir)
- [ ] Authentification utilisateurs
- [ ] Synchronisation cloud
- [ ] Partage de cotisations en temps réel
- [ ] Notifications push
- [ ] Export PDF/Excel avancé
- [ ] Intégration API de paiement (Wave, Orange Money)
- [ ] Mode hors ligne amélioré

## 📞 Support

Pour toute question ou problème :
- Ouvrez une [issue](https://github.com/LordPhenixDeNetra/LimaDioxeMobile/issues)
- Contactez-nous à : netradevlpdn@gmail.com

---

**Lima Dioxe** - Simplifiez vos cotisations collectives 🚀
