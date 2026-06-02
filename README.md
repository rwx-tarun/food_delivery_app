# 🍔 Foodie — Flutter Food Ordering App

A modern, clean food-ordering app scaffold built with **Flutter** and **Bloc**.
Auth flow, restaurant browsing, search, categories, cart, and a demo checkout —
all wired with a swappable mock backend so it runs the moment you clone it.

## Getting started

```bash
flutter pub get
flutter run
```

Demo login is pre-filled on the sign-in screen (`demo@foodie.com` / `password`).
Any email containing `@` and a 6+ character password works (it's a mock).

## State management — why Bloc

| Concern        | Pattern used | Why                                                      |
| -------------- | ------------ | -------------------------------------------------------- |
| Authentication | `Bloc`       | Clear events (login/signup/logout) + a stream-driven session make the full event→state model worth the boilerplate. |
| Cart           | `Cubit`      | Simple imperative methods (`add`, `decrement`, `clear`). No need for events. |
| Restaurants    | `Cubit`      | Load + filter state; lightweight.                        |

Cubit is Bloc's lighter sibling — same library, less ceremony. Using both shows
when each fits. Provider would also work for an app this size, but Bloc scales
better as order tracking, payments, and live updates get added.

## Architecture

```
lib/
├── main.dart                 # Composition root — picks repository implementations
├── app.dart                  # Providers (repos + blocs) + MaterialApp.router
├── core/
│   ├── theme/                # Colors + Material 3 theme (Poppins via google_fonts)
│   └── router/               # go_router with auth-guarded redirects
├── data/
│   ├── models/               # AppUser, Restaurant, MenuItem, CartItem (Equatable)
│   └── repositories/         # AuthRepository + RestaurantRepository (interfaces + mocks)
├── blocs/
│   ├── auth/                 # AuthBloc + events + state
│   ├── cart/                 # CartCubit
│   └── restaurant/           # RestaurantCubit
└── presentation/
    ├── screens/              # splash, login, signup, home shell, detail, cart
    └── widgets/              # RestaurantCard, AppImage
```

The UI only ever talks to Blocs; Blocs only talk to repository *interfaces*.
That layering is what makes the data source swappable and the logic testable.

## Plugging in a real backend

Repositories are interfaces with mock implementations. To go live, write a real
implementation and change one line in `main.dart`:

```dart
// main.dart
final authRepository = FirebaseAuthRepository(); // instead of MockAuthRepository()
```

```dart
class FirebaseAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> get authStateChanges =>
      FirebaseAuth.instance.authStateChanges().map(_toAppUser);
  // ...implement login / signUp / logout
}
```

Nothing in the UI or Blocs changes — that's the point of the layering.

## Tests

```bash
flutter test
```

`test/app_test.dart` covers the cart logic and the auth login/error paths
using `bloc_test`.

## Notes

- Restaurant/food images load from Unsplash over the network. Swap them for
  bundled assets in `data/repositories/restaurant_repository.dart` for offline use.
- Checkout is a demo confirmation sheet — no payment integration.
- Dependency versions use caret ranges; `flutter pub get` resolves compatible
  ones. If a package pulls a breaking major, run `flutter pub outdated`.
