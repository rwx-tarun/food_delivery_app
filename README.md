# 🍛 CurryNest

A food ordering app built with **Flutter** and **Bloc**. Browse restaurants,
build a cart, check out, and follow your order live, both in the app and in a
live notification.

It runs on built-in demo data, so you can try the whole flow without a backend.

![Home, restaurant menu and order tracking screens](docs/screenshots/overview.png)

## Features

- **Browse:** restaurants with search, categories, ratings and delivery times
- **Cart and checkout:** quantities, delivery address and payment method
- **Live order tracking:** confirmed, preparing, on the way, delivered
- **Order history**
- **Sign in:** demo accounts by default, with Firebase Auth code ready to switch on
- **Settings:** light and dark theme, and language (English, Hindi, Tamil, Telugu)
- **Offline banner** when the connection drops

## Live order tracking

The live notification starts when an order is placed, updates at each step, and
goes away shortly after delivery.

![Order tracking screen with the live notification](docs/screenshots/live-tracking.png)

![The live notification at each order status](docs/screenshots/live-notification.png)

| Platform | What you see | Status |
| --- | --- | --- |
| Android 16+ | Live notification with progress bar, and a status bar chip | Tested on an emulator |
| Android 8 to 15 | Notification with a progress bar | Not tested yet |
| iOS 16.1+ | Dynamic Island and lock screen card | Code written, not built or tested yet |
| Web | In-app tracking only | |

![Design preview of the Dynamic Island on iPhone](docs/screenshots/dynamic-island-preview.png)

_Images are styled for presentation. The Dynamic Island image is a design preview._

Updates arrive only while the app is running. Updating a closed app needs a
server that sends push notifications, which is not part of this project yet.

## Getting started

You need Flutter 3.44 or newer.

```bash
flutter pub get
flutter run
```

The sign-in screen is pre-filled with a demo account. Any email containing `@`
and any password of 6 or more characters also works.

### Android

The Gradle build reads signing details from `android/key.properties`, which is
not in the repo. Create it before your first Android build:

```properties
storeFile=/path/to/your-keystore.jks
storePassword=your-store-password
keyAlias=your-key-alias
keyPassword=your-key-password
```

### iOS

In Xcode, open `ios/Runner.xcworkspace`. Under **Signing & Capabilities**, choose
your team for both **Runner** and **OrderWidget**, and check that both use the App
Group `group.com.zesty.food`.

### See the live notification

1. Add something to the cart and place an order.
2. Allow notifications when asked.
3. Go to the home screen. The demo order moves one step every 8 seconds.

## Project structure

```text
lib/
├── main.dart           # Chooses which repositories the app uses
├── app.dart            # Providers, theme and router
├── core/               # Theme, routes and translations
├── blocs/              # Auth, cart, checkout, orders, restaurants, settings
├── data/
│   ├── models/
│   ├── repositories/   # Interfaces with demo implementations
│   └── services/       # Live notification
└── presentation/       # Screens and widgets
android/app/src/main/kotlin/   # Android live notification design
ios/OrderWidget/               # Dynamic Island and lock screen design
```

Screens talk to Blocs, and Blocs talk to repository interfaces. To connect a real
backend, write a new repository and swap it in `main.dart`. The screens stay the
same.

## Using Firebase Auth

Firebase starts with the app, but sign-in uses demo accounts. To use real ones:

1. Enable the sign-in providers you want in the Firebase console.
2. In `lib/main.dart`, replace `MockAuthRepository()` with
   `FirebaseAuthRepository()` and import it.

Email sign-in needs only those steps. The others need more setup:

- **Google:** add your app's SHA-1 fingerprint in Firebase and download a new
  `google-services.json`. iOS and web also need a Google client ID.
- **Apple:** add the **Sign in with Apple** capability in Xcode.

To use your own Firebase project, run `flutterfire configure`.

## Tests

```bash
flutter test
```

The tests cover the cart, sign-in, and live notification logic.

## Still demo only

- Restaurants, orders and payments use demo data. No real payment is taken.
- Search on the bottom bar is a placeholder. Use the search box on Home.
- Food photos load from Unsplash, so they need a connection.

## Built with

[Flutter](https://flutter.dev) ·
[flutter_bloc](https://pub.dev/packages/flutter_bloc) ·
[go_router](https://pub.dev/packages/go_router) ·
[Firebase](https://firebase.google.com/docs/flutter/setup) ·
[live_activities](https://pub.dev/packages/live_activities)
