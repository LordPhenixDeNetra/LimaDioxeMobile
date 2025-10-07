# 🧾 **Cahier des charges – Application de gestion de cotisations**

---

## 1️⃣. Présentation générale

### 🧠 **Nom du projet (provisoire)**

> **LIMA DIOXE** – Application mobile de gestion et de suivi de cotisations.

### 🎯 **Objectif du projet**

Permettre à un groupe de personnes (amis, collègues, membres d’une association, etc.) de créer, gérer et suivre facilement des **cotisations collectives**.
Chaque participant peut verser le montant de son choix, et l’application calcule automatiquement :

* le total collecté,
* la part individuelle en pourcentage,
* et l’historique complet des versements.

---

## 2️⃣. Objectifs fonctionnels

### 2.1. **Fonctionnalités principales**

* **Création d’une cotisation**

  * Nom du projet (ex : “Voyage 2025”, “Caisse de mariage”)
  * Objectif (montant total souhaité)
  * Date limite (optionnelle)

* **Ajout de participants**

  * Nom, téléphone ou email
  * Rattachement à une cotisation

* **Enregistrement des versements**

  * Montant versé
  * Date du versement
  * Moyen de paiement (Wave, OM, espèces…)
  * Commentaire facultatif

* **Calculs automatiques**

  * Total collecté
  * Total individuel par participant
  * Pourcentage de contribution

* **Affichage synthétique**

  * Liste des cotisations
  * Détails d’une cotisation (participants + montants + pourcentages)
  * Détails d’un participant (historique des versements)
  * Graphiques de répartition (camembert ou barres)

---

### 2.2. **Fonctionnalités secondaires**

* Export des données (PDF / Excel / CSV)
* Recherche et tri (par nom, date, montant)
* Notifications locales (rappel d’échéance)
* Mode clair/sombre
* Sauvegarde automatique des données locales
* (Évolution possible) : synchronisation cloud / partage multi-utilisateurs

---

## 3️⃣. Objectifs techniques

### 3.1. **Technologie choisie**

* **Frontend (application mobile)** : Flutter (Dart)
* **Base de données locale** : SQLite (`sqflite`)
* **Gestion d’état** : Provider ou Riverpod
* **Compatibilité** : Android, iOS, Web (optionnel)

### 3.2. **Backend (phase ultérieure)**

* API REST (Node.js, Laravel ou Firebase)
* Authentification multi-utilisateurs
* Stockage cloud (FireStore ou PostgreSQL)

---

## 4️⃣. Architecture technique

### 4.1. **Modèle de données**

#### Tables principales :

| Table          | Description                                |
| -------------- | ------------------------------------------ |
| `cotisations`  | Contient les projets de collecte           |
| `participants` | Contient les membres liés à une cotisation |
| `versements`   | Historise chaque paiement individuel       |

Relations :

```
Cotisation (1) → (N) Participant (1) → (N) Versement
```

### 4.2. **Structure du code Flutter**

```
lib/
├── main.dart
├── models/
│   ├── cotisation.dart
│   ├── participant.dart
│   └── versement.dart
├── services/
│   └── database_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── cotisation_detail.dart
│   ├── add_cotisation.dart
│   ├── add_versement.dart
│   └── participant_detail.dart
├── widgets/
│   ├── cotisation_card.dart
│   ├── participant_tile.dart
│   └── chart_widget.dart
└── utils/
    └── format.dart
```

---

## 5️⃣. Interface utilisateur (UX / UI)

### 5.1. **Principes**

* Design sobre, intuitif et responsive
* Navigation par onglets ou Drawer (menu latéral)
* Palette de couleurs modernes (bleu / vert / blanc)
* Typographie Google Fonts (Poppins / Inter)

### 5.2. **Écrans clés**

#### 🏠 Accueil

* Liste de toutes les cotisations
* Bouton “+” pour en créer une nouvelle

#### ➕ Nouvelle Cotisation

* Formulaire (nom, objectif, date limite)
* Bouton “Enregistrer”

#### 📋 Détail Cotisation

* Liste des participants + montants + pourcentages
* Total collecté / objectif
* Bouton “Ajouter un versement”
* Graphique circulaire de répartition

#### 👤 Détail Participant

* Total cumulé
* Liste des versements (avec date et moyen)
* Bouton “+ Nouveau versement”

#### 💸 Ajouter un versement

* Sélection participant
* Saisie du montant, date, moyen de paiement
* Enregistrement + recalcul des totaux

---

## 6️⃣. Sécurité et fiabilité

* Données stockées localement (base SQLite chiffrée si besoin)
* Sauvegarde / export possible
* Validation des entrées (pas de champs vides ou de montants négatifs)
* Gestion des erreurs (try/catch sur DB)

---

## 7️⃣. Planning de développement (estimation MVP)

| Étape                                           | Durée estimée | Description                   |
| ----------------------------------------------- | ------------- | ----------------------------- |
| Étude et maquettes                              | 1 semaine     | UX/UI + validation des écrans |
| Mise en place projet Flutter                    | 2 jours       | Arborescence, dépendances     |
| Base de données SQLite                          | 3 jours       | Tables, modèles, CRUD         |
| Écrans principaux (Home, Cotisation, Versement) | 1 semaine     | Navigation + UI               |
| Calculs et graphiques                           | 3 jours       | Pourcentages + charts         |
| Tests et optimisations                          | 3 jours       | Validation du MVP             |

**Durée totale estimée : ~3 semaines (MVP complet)**

---

## 8️⃣. Évolutions futures

* Authentification utilisateurs
* Cotisations partagées en ligne (multi-device)
* Paiement intégré (Wave / OM API)
* Tableau de bord statistiques
* Export cloud / sauvegarde automatique
* Inviter des membres par lien ou QR code

---

## 9️⃣. Conclusion

Ce projet a pour but de faciliter la **gestion transparente et automatisée** des cotisations.
Grâce à Flutter, l’application sera **rapide, fluide, multiplateforme** et prête à évoluer vers un modèle en ligne collaboratif.