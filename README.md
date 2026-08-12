# Nova Store — Flutter E-Commerce App

A fully functional e-commerce app built with Flutter, backed by the
[Fake Store API](https://fakestoreapi.com).

## Features

- Login via `/auth/login` (demo credentials pre-filled: `mor_2314` / `83r5^_`)
- Session persisted locally — stays logged in after restart
- Product catalog (`/products`) with a responsive grid (2–5 columns based on screen width)
- Product detail page with quantity selector
- Browse by category (`/products/categories`, `/products/category/:name`)
- Live search by product title
- Cart with quantity management (add / increment / decrement / remove / clear)
- Cart persisted locally — survives app restart
- Profile page from `/users/:id`
- Loading, empty, and error states everywhere data is fetched, each with retry
- Lavender & white visual theme throughout

## Getting started

```bash
flutter create .        # generates the platform folders (android/ios/web/...)
flutter pub get
flutter run
```

Requires Flutter 3.x (Dart 3). No API key is needed — Fake Store API is public.

## Architecture

The project follows a simple layered structure so responsibilities stay
separated and each piece is easy to test or swap out on its own:

```
lib/
├── core/
│   ├── theme/            # Centralized lavender/white ThemeData
│   └── constants/        # API endpoint strings
├── data/
│   ├── models/           # Plain Dart classes: Product, AppUser, CartItem
│   └── services/
│       ├── api_service.dart      # All HTTP calls, one ApiException type
│       └── storage_service.dart  # SharedPreferences: session + cart
├── providers/             # ChangeNotifier state management (Provider package)
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   └── cart_provider.dart
├── screens/                # One file per screen/tab
│   └── widgets/            # Shared UI: ProductCard, Loading/Error/Empty views
└── main.dart               # Providers wiring + auth-gated routing
```

**Why this split:**
- **Models** never talk to the network — they only parse/serialize JSON.
- **Services** are the only place that calls `http` or `SharedPreferences`.
  If the backend changes, only `api_service.dart` changes.
- **Providers** hold UI state and call services. Screens never call
  services directly — they only read/react to providers via `Provider`/`Consumer`.
- **Screens/widgets** are as dumb as possible: they render whatever state
  the provider currently holds (loading / error / empty / loaded).

### State management

Uses the **Provider** package with `ChangeNotifier`:
- `AuthProvider` — login state, session restore, current user profile
- `ProductProvider` — product list, categories, active category filter, search query
- `CartProvider` — cart contents, persists to local storage on every mutation

### Local persistence

`shared_preferences` stores two things as JSON:
- the login session (token, username, user id) — restored on app start
- the cart (list of `{product, quantity}`) — restored on app start

### Auth note

Fake Store API's `/auth/login` only returns a token, not a user id. After a
successful login, the app fetches `/users` once and matches by `username` to
get a real profile to show on the Profile screen — this id is what gets saved
locally so profile can be reloaded on next launch without logging in again.

## Git workflow

This repo is set up for incremental, meaningful commits. Suggested commit
sequence when building the project step by step:

```
chore: scaffold Flutter project structure
feat: add data models (Product, AppUser, CartItem)
feat: add API service layer
feat: add local storage service for session and cart
feat: add lavender/white app theme
feat: add auth provider with login/session restore
feat: add product provider with category filter and search
feat: add cart provider with persistence
feat: add login screen
feat: add home screen with product grid and search
feat: add product detail screen
feat: add category browsing screens
feat: add cart screen with quantity management
feat: add profile screen
feat: wire up navigation and auth gating in main.dart
docs: add README
```

Initialize and push:

```bash
git init
git add .
git commit -m "e commerce final release"
git branch -M master
git remote add origin https://github.com/NejwaNova/E-Commerance.git
git push -u origin master
```

## Known trade-offs (by design, given the API's scope)

- Fake Store API has no orders/checkout endpoint, so "Checkout" shows a
  confirmation message rather than placing a real order.
- Fake Store API's login endpoint accepts almost any username/password
  pair that exists in `/users`; there's no real password hashing to test against.
