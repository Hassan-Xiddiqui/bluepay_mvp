# BluePay MVP

BluePay is a polished Flutter fintech wallet prototype. It uses Flutter, Supabase, Riverpod, and GoRouter to demonstrate a simple wallet flow with authentication, wallet balance, add money, send money, transaction history, and profile screens.

This is an MVP/prototype, not a production banking app. It does not include real banking integrations, KYC, card processing, PCI handling, fraud systems, or regulated money movement.

## Tech Stack

- Flutter and Dart
- Supabase Auth and Database
- Riverpod for state management
- GoRouter for navigation
- Material Design components with a custom fintech theme

## Project Structure

```text
lib/
  app.dart
  main.dart
  core/
    constants.dart
    theme/
  features/
    auth/
    home/
    profile/
    transactions/
    wallet/
  routing/
  shared/
supabase/
  schema.sql
```

## Requirements

Install these before running the app:

- Flutter SDK
- Dart SDK, included with Flutter
- Android Studio or VS Code with Flutter extensions
- Android SDK/emulator, or a connected Android device
- A Supabase project

Check Flutter setup:

```bash
flutter doctor
```

## Setup

Clone the repository:

```bash
git clone <your-repo-url>
cd bluepay_mvp
```

If the project does not include generated Flutter platform folders such as `android/`, generate them:

```bash
flutter create . --platforms=android,web
```

Install dependencies:

```bash
flutter pub get
```

## Supabase Setup

1. Create a Supabase project.
2. Open the Supabase SQL Editor.
3. Run the full SQL file:

```text
supabase/schema.sql
```

4. Enable Email/Password auth in Supabase Authentication settings.
5. Update Supabase config in:

```text
lib/core/constants.dart
```

Use your own project URL and anon key:

```dart
static const supabaseUrl = 'YOUR_SUPABASE_URL';
static const supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

The anon key is expected to be used in a client app, but the database must rely on Row Level Security policies. Do not put service role keys in the Flutter app.

## Run

Start an emulator or connect a device, then run:

```bash
flutter run
```

For web:

```bash
flutter run -d chrome
```

## Test Flow

1. Register a new account.
2. Confirm the email if Supabase email confirmation is enabled.
3. Log in.
4. Add money to the wallet.
5. Register a second account if you want to test sending money.
6. Send money to the second account's email.
7. Check transaction history and profile.

## Notes

- This is a learning/portfolio MVP.
- Add Money is a simulated wallet top-up through a Supabase RPC.
- Send Money is an internal prototype transfer between registered Supabase users.
- Real financial apps require licensed payment/banking providers, security reviews, compliance, audit logging, and production-grade controls.
