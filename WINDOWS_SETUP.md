# Windows Setup Guide (beginner-friendly)

You don't need to install everything by hand. The script does it for you.

## What the script installs

- **Git** — saves your code history
- **Android Studio** — lets you run the app on a virtual Android phone
- **VS Code** — where you write the code
- **Flutter SDK** — the framework itself, into `C:\src\flutter`

## How to run it

1. Copy `tool/setup-windows.ps1` to your Windows computer (any folder).
2. Open a terminal in that folder (Shift + right-click the folder → "Open PowerShell window here").
3. Run:
   ```
   powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1
   ```
4. Wait. It downloads about 2–3 GB total, so it takes a while.
5. When it says DONE, close the window and open a **new** terminal.

## After the script (3 small steps)

1. In the new terminal, run:
   ```
   flutter doctor
   ```
   Fix anything it marks with a red X (it tells you exactly what to do).
2. Then run:
   ```
   flutter doctor --android-licenses
   ```
   Press `y` whenever it asks.
3. Open VS Code → Extensions (left sidebar) → install **Flutter** and **Dart**.

## Verify everything works

```
flutter create --org com.example demo_app
cd demo_app
flutter run
```

If a demo counter app launches (on an emulator or Chrome), your setup is
complete. Tell Muse "setup is done" and we'll continue with Milestone 2
(Firebase + login).

## If something goes wrong

- `winget` not found → install "App Installer" from the Microsoft Store first.
- Script blocked → you skipped `-ExecutionPolicy Bypass`; re-run with it.
- `flutter` not recognized → you didn't open a NEW terminal after the script.
- Android licenses fail → open Android Studio once, let it finish its own
  first-time setup, then retry.

## Firebase setup (needed before the app can log in)

1. Go to https://console.firebase.google.com and create a project
   (any name, e.g. `tutor-finder-fyp`). Google Analytics can stay off.
2. Click **Add app → Android**. Package name must be exactly:
   `com.as3.tutorfinder`
3. Download **`google-services.json`** and put it in the project folder
   `android/app/` (next to `build.gradle.kts`).
4. In the Firebase console left menu:
   - **Authentication → Sign-in method → Email/Password → Enable**
   - **Firestore Database → Create database** (production mode)
   - **Storage → Get started**
5. Paste the security rules:
   - Firestore → Rules tab → replace with the contents of `firestore.rules`
     in this repo → Publish.
   - Storage → Rules tab → replace with `storage.rules` → Publish.
6. Run the app:
   ```
   flutter pub get
   flutter run
   ```
   Pick your Android emulator or a real Android phone with USB debugging.

## Making an admin account

Admin rights come from a Firebase **custom claim**, set server-side only.
After registering your account in the app, set the claim once with the
Firebase Admin SDK (or ask the project owner). The app then opens the
Admin panel automatically on next login.

## Team workflow (GitHub)

- Everyone clones this repo and works on their own branch.
- `google-services.json` is the same file for the whole team — get it from
  the project owner, never commit it (it is in `.gitignore`).
- Push your branch and open a Pull Request; the owner merges.
