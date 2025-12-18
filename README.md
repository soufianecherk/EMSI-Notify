# emsi_notify

A Flutter mobile application for centralized and real-time academic schedule management at EMSI.

## Getting Started

EMSI Notify is a Flutter application designed to help students easily access their weekly schedule and stay informed about last-minute academic changes such as professor absences or online classes.

The application replaces static Excel/PDF schedules and scattered email notifications with a dynamic, cloud-based solution powered by Firebase.

## Features

- Secure authentication using Email/Password or Google Sign-In
- Student group selection (e.g. IIR12)
- Weekly timetable display
- Visual status indicators for courses:
  - Blue: Normal course
  - Yellow: Professor absent
  - Grey: Online course
- Real-time data synchronization using Cloud Firestore
- Modern dark mode UI based on Material Design 3

## Architecture

This project follows the BLoC (Business Logic Component) architecture to ensure a clean separation between UI, business logic, and data layers.

## Technologies Used

- Flutter & Dart
- Firebase Authentication
- Cloud Firestore
- flutter_bloc
- Google Sign-In
- Material Design 3

## Resources

A few resources to get you started with Flutter and the tools used in this project:

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup)
- [BLoC Library](https://bloclibrary.dev/)
- [Material Design 3](https://m3.material.io/)
- [Pub.dev – Dart Packages](https://pub.dev/)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
