# Eangly Store

A Flutter e-commerce app that runs on phones, tablets, desktop and the web from one codebase.

## Project structure

```
lib/
  main.dart                 App entry point
  core/                     Shared by every platform
    app.dart                Root MaterialApp (theme, locale, routes, background)
    layout/                 AppLayout: picks bottom bar, sidebar or web top bar
    navigation/             MainShell (switches app/web shell) and tab state
    router/                 Named routes and deep-link handling
    theme/                  Colors, text styles, light and dark themes
    storage/ network/       Local storage and the HTTP client
    localization/           English and Khmer strings
    widgets/                Reusable UI: dialogs, snack bars, skeletons,
                            motion, discount badge, background
  features/                 Shared logic and screens, one folder per feature
    <feature>/model         Data classes
    <feature>/provider      Riverpod state and controllers
    <feature>/data          Data sources (product catalog, API)
    <feature>/ui            Screens and widgets used on every platform
  app/                      Mobile and desktop-app only UI
    shell/                  Floating bottom bar and desktop sidebar
    explore/                Full-screen swipe feed for Explore
  web/                      Website only UI
    shell/                  Website top navigation bar
    explore/                Explore gallery (trending, categories, deals)
    widgets/                Site footer
```

Rules of thumb:

- Business logic (models, providers, pricing, cart, orders) lives in `features/` and is never duplicated per platform.
- A screen that works everywhere goes in `features/<feature>/ui`. A screen or widget that only makes sense on phones goes in `app/`, and one that only makes sense on the website goes in `web/`.
- `core/layout/app_layout.dart` is the single place that decides which layout is used.
- Small building blocks used in several places (badges, skeletons, buttons) belong in `core/widgets/`.

## Running

```powershell
flutter run -d chrome
```

```powershell
flutter test
```

Products load from `assets/data/products.json`. To load them from a real API instead, pass its address:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=https://your-api.com
```
