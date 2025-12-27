# flutter_app_2251172360

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase & Seeding Sample Data

This project is configured to use Firebase. Before running the app:

- Ensure you have a Firebase project and the generated `firebase_options.dart` is present in `lib/services` (already included).
- Add your `.env` file at project root if you use environment variables for Firebase (the app loads `.env`).

Running locally (debug):

1. Install dependencies:

```bash
flutter pub get
```

2. Run the app in debug mode:

```bash
flutter run
```

3. Open the Admin screen (in-app) and use the "Seed All Data" button (available in debug mode) to populate Firestore with:
	- 5 sample customers
	- 15 sample products across categories
	- 8 sample orders in various statuses

Notes:
- The seeder will skip insertion if there is already sufficient data (>=5 customers, >=15 products, >=8 orders).
- CRUD operations are implemented via repository classes in `lib/repositories` and used by the UI screens under `lib/screens`.
- Real-time updates use Firestore snapshots (streams) and are wired in list screens (e.g., orders, products, customers).

If you want to force a reseed, remove or reduce the data in your Firestore console collections (`customers`, `products`, `orders`) and press the seed button again.

