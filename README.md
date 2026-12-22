# expense-tracker-project

A personal monthly budgeting app built with Flutter. There is no server: each user signs in
with Google and their data is stored in a **Google Sheet in their own Drive**.

Each month gets its own **budget**, split into three sections, and every line tracks a
**projected** amount against an **actual** amount:

- **Income**: e.g. Salary / Wages
- **Savings**: e.g. Emergency Fund
- **Expenses**: grouped into categories (the app creates *Fixed Expenses* and *Variable Expenses* by default)

The Summary tab rolls these up into totals, net income, % of income saved, and disposable income.

## How storage works

On first sign-in the app creates a spreadsheet called **Expense Tracker** in the user's Drive.
On later sign-ins it finds that spreadsheet again (by a hidden Drive tag, so renaming or
moving it is fine) and reads and writes it. If a tab has been deleted, it is re-created.

The app asks only for the `drive.file` permission, so it can see **only the files it created**,
not the rest of the user's Drive.

The spreadsheet has one tab per table. Row 1 is a header and column A is a numeric `id`:

| Tab | Columns |
|---|---|
| `Budgets` | id, month, year, label, created_at |
| `Income` | id, budget_id, name, projected, actual, order |
| `Savings` | id, budget_id, name, projected, actual, order |
| `ExpenseCategories` | id, budget_id, name, order |
| `ExpenseItems` | id, category_id, name, projected, actual, order |

You can edit values directly in Sheets and they will show up in the app after a refresh.
**Don't reorder, insert or rename columns**: the app reads columns by position.

## Structure

```
expense-tracker-project/
└── mobile/
    └── lib/
        ├── main.dart                 # Restores Google session, routes to Login or Home
        ├── config/google_config.dart # OAuth client IDs (via --dart-define)
        ├── models/                   # Data classes, parsed from sheet rows
        ├── services/
        │   ├── auth_service.dart     # Google Sign-In + authorized API clients
        │   ├── sheets_store.dart     # Find/create the spreadsheet; read & append rows
        │   ├── budget_service.dart   # Budget-level operations on top of the store
        │   └── suggestion_service.dart # On-device name suggestions
        ├── screens/                  # Login, Home, Budget detail
        ├── widgets/                  # Add-entry sheet, entry tile, summary card
        └── theme/                    # App colours
```

## Google Cloud setup (one time)

1. In the [Google Cloud Console](https://console.cloud.google.com/), create a project.
2. **APIs & Services → Library**: enable **Google Sheets API** and **Google Drive API**.
3. **Google Auth Platform → Branding / Audience**: configure the consent screen as *External*.
   While it is in *Testing* mode, add each Gmail account that will use the app under **Test users**.
4. **Data Access**: add the scope `https://www.googleapis.com/auth/drive.file`.
5. **Clients**: create two OAuth clients:
   - **Web application**: no settings needed. Copy its client ID; this is your `GOOGLE_SERVER_CLIENT_ID`.
   - **Android**: package name `com.expensetracker.expense_tracker` and the SHA-1 of your
     signing key. For the debug key:
     ```bash
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
     Add a second Android client with your release key's SHA-1 when you publish.
   - *(iOS only)* an **iOS** client with bundle ID `com.expensetracker.expenseTracker`; see the
     [google_sign_in_ios setup](https://pub.dev/packages/google_sign_in_ios#ios-integration).

Client IDs are not secrets, but they're passed in at build time rather than committed.

## Running

Requires the Flutter SDK (Dart >= 3.0) and the Android SDK (or Xcode for iOS).
Google Sign-In supports **Android, iOS and macOS** in this app; Windows/Linux desktop are not supported.

```bash
cd mobile
flutter pub get
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

Release build:

```bash
flutter build apk --release --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

### Troubleshooting sign-in

- **"serverClientId must be provided"**: you forgot the `--dart-define`.
- **Sign-in sheet closes immediately / `DEVELOPER_ERROR`**: the SHA-1 or package name on the
  Android OAuth client doesn't match the key the app was signed with.
- **"Access blocked: app has not completed verification"**: add the account under *Test users*.

## Tests

```bash
cd mobile
flutter test
```

On Windows, `flutter test` fails to start if the project path contains an apostrophe
(e.g. `C:\Users\Jane's PC\...`). Map the folder to a drive letter and run from there:
`subst T: "<path to mobile>"`, `T:`, `flutter test`, then `subst T: /D`.
