# EMSI_notify

Une application mobile Flutter pour la gestion centralisée et en temps réel des emplois du temps académiques à l’EMSI.

## Getting Started

EMSI Notify est une application développée avec Flutter qui permet aux étudiants de consulter facilement leur emploi du temps hebdomadaire et d’être informés des changements de dernière minute tels que les absences des professeurs ou les cours en distanciel.

L’application remplace les emplois du temps statiques (Excel / PDF) et les notifications dispersées par email par une solution moderne, dynamique et connectée au cloud grâce à Firebase.

## Fonctionnalités

- Authentification sécurisée par Email / Mot de passe ou Google Sign-In
- Sélection et sauvegarde du groupe étudiant (ex : IIR12)
- Affichage dynamique du planning hebdomadaire
- Indicateurs visuels des statuts des cours :
  - Bleu : Cours normal
  - Jaune : Professeur absent
  - Gris : Cours en distanciel
- Synchronisation des données en temps réel via Cloud Firestore
- Interface moderne en mode sombre basée sur Material Design 3

## Architecture

Ce projet suit l’architecture BLoC (Business Logic Component) afin d’assurer une séparation claire entre l’interface utilisateur, la logique métier et la couche de données.

## Technologies utilisées

- Flutter & Dart
- Firebase Authentication
- Cloud Firestore
- flutter_bloc
- Google Sign-In
- Material Design 3

## 🚧 Améliorations futures

- 🔔 Notifications push en temps réel
- 📶 Mode hors ligne (cache local)
- 👨‍🏫 Interface administrateur / délégué
- 📊 Statistiques et historique

## 👨‍💻 Auteurs

- Soufiane Cherkaoui  
- Loubna Sghir  

🎓 EMSI – 5ᵉ année Ingénierie Informatique & Réseaux  
📅 Année universitaire 2025–2026  

**Encadrant :** Pr. Anass Deroussi

## 📚 Ressources

- Flutter → https://docs.flutter.dev  
- Firebase → https://firebase.google.com/docs/flutter  
- BLoC → https://bloclibrary.dev  
- Material Design 3 → https://m3.material.io  

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
