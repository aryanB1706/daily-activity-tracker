# Activity Tracker

A Flutter activity tracking assignment that helps users record and review daily wellness data such as steps, food intake, and water consumption. The app uses GetX for state management, navigation, and dependency injection, with Firebase Authentication and Cloud Firestore powering the backend.

## Features

- Email and password authentication using Firebase Auth.
- User registration, login, logout, and auth-based route handling.
- Daily activity dashboard showing steps, food intake, and water consumption.
- Bottom sheet form to add or update the current day's activity.
- Firestore-backed activity storage under each authenticated user.
- Real-time activity updates using Firestore streams.
- History screen with day-wise activity logs sorted by newest first.
- Form validation for steps, food intake, and water consumption.
- Responsive Material UI with dashboard and history navigation.

## Tech Stack

- **Flutter**: Cross-platform UI framework.
- **Dart**: Application programming language.
- **GetX**: State management, routing, bindings, and dependency injection.
- **Firebase Core**: Firebase initialization.
- **Firebase Auth**: User authentication.
- **Cloud Firestore**: Backend database for activity records.
- **Material Design**: App UI components and theming.

## Project Structure

```text
lib/
  app/
    core/
      bindings/          # Initial app dependencies
    data/
      models/            # Activity data model
      services/          # Firebase Auth service
    modules/
      auth/              # Login and registration flow
      dashboard/         # Daily activity tracking UI and controller
      history/           # Activity history view
      home/              # Main shell with bottom navigation
    routes/              # GetX app routes and pages
  firebase_options.dart  # Firebase platform configuration
  main.dart              # App entry point
```

## Screenshots

> Add screenshots of the completed app below.

| Login | Dashboard | History |
| --- | --- | --- |
| ![Login Screenshot](screenshots/login.png) | ![Dashboard Screenshot](screenshots/dashboard.png) | ![History Screenshot](screenshots/history.png) |

## Getting Started

### Prerequisites

- Flutter SDK installed.
- A configured Firebase project.
- Firebase Authentication enabled with the Email/Password provider.
- Cloud Firestore enabled.

### Installation

1. Clone the repository.

```bash
git clone <repository-url>
cd activity_tracker
```

2. Install dependencies.

```bash
flutter pub get
```

3. Verify Firebase configuration.

The project includes generated Firebase configuration files such as `lib/firebase_options.dart` and `android/app/google-services.json`. If you connect it to a different Firebase project, regenerate these files using FlutterFire CLI:

```bash
flutterfire configure
```

4. Run the app.

```bash
flutter run
```

## Firebase Backend

The app stores activity data in Cloud Firestore for the currently authenticated user. Each user's activity entries are saved in a nested collection:

```text
users/{userId}/activities/{yyyy-MM-dd}
```

Each activity document contains the selected date, step count, food intake, and water consumption value.

## State Management

GetX is used throughout the app for:

- Reactive UI updates with observable values.
- Controller lifecycle management.
- Dependency injection through bindings.
- Named route navigation.
- Authentication state redirects.

## Testing and Analysis

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

## Assignment Notes

This project demonstrates a clean Flutter implementation of an Activity Tracker using GetX and Firebase. It includes authentication, real-time backend syncing, structured modules, and a simple user flow for logging and reviewing daily activity.
