# Running Monero Academy in Android Studio

This guide takes you from a fresh computer to the app running on an Android
emulator or your own phone. It is written for Windows. Notes for macOS and Linux
are given where things differ.

The project was built and checked with **Flutter 3.50 (Dart 3.14)**. Any newer
stable Flutter should also work.

---

## 1. Install Git

Flutter needs Git.

- Windows: download and install it from <https://git-scm.com/download/win>
  (the default options are fine).
- macOS: run `xcode-select --install` in a terminal.
- Linux: `sudo apt install git` (or your distribution's equivalent).

Check: open a new terminal and run `git --version`.

## 2. Install Android Studio

1. Download Android Studio from <https://developer.android.com/studio> and
   install it with the default options.
2. Start it. The **Setup Wizard** opens: choose **Standard**, accept the
   licenses, and let it download the Android SDK, the emulator and a system
   image. This takes a while.

## 3. Install the Flutter SDK

1. Follow the official guide for your OS:
   <https://docs.flutter.dev/get-started/install>. Choose **Android** as the
   target platform.
2. In short, on Windows:
   - Download the Flutter SDK zip (stable channel) from that page.
   - Extract it to a folder **without spaces or special characters**, for
     example `C:\src\flutter`. Do not put it in `C:\Program Files`.
   - Add `C:\src\flutter\bin` to your **Path**: Start menu, search
     "environment variables", **Edit the system environment variables**,
     **Environment Variables…**, select **Path** under *User variables*,
     **Edit**, **New**, paste `C:\src\flutter\bin`, then **OK** everywhere.
   - On macOS/Linux, extract to e.g. `~/development/flutter` and add
     `export PATH="$HOME/development/flutter/bin:$PATH"` to `~/.zshrc` or
     `~/.bashrc`.
3. Open a **new** terminal and run:

   ```bash
   flutter --version
   ```

## 4. Finish the Android setup

1. In Android Studio, open **Settings** (on the Welcome screen:
   **Customize › All settings…**; macOS: **Android Studio › Settings…**).
2. Go to **Languages & Frameworks › Android SDK › SDK Tools**.
3. Tick **Android SDK Command-line Tools (latest)** and click **Apply**.
4. Back in a terminal, accept the Android licenses (answer `y` to each):

   ```bash
   flutter doctor --android-licenses
   ```

5. Run the health check:

   ```bash
   flutter doctor
   ```

   You want green checks for **Flutter**, **Android toolchain** and
   **Android Studio**. Warnings about Chrome, Visual Studio or Xcode don't
   matter for this project.

## 5. Install the Flutter plugin in Android Studio

1. **Settings › Plugins › Marketplace**.
2. Search **Flutter**, click **Install**. Accept when it offers to install the
   **Dart** plugin too.
3. Restart Android Studio.
4. If Android Studio doesn't find Flutter: **Settings › Languages & Frameworks ›
   Flutter**, set **Flutter SDK path** to your folder (e.g. `C:\src\flutter`).

## 6. Get the project

Choose one:

- **From GitHub (recommended):** on the Welcome screen click
  **Get from VCS** (or **Clone Repository**), paste
  `https://github.com/caveman01011/monero-academy`, choose a folder, **Clone**.
- **From the zip:** extract `monero_academy.zip`, then on the Welcome screen
  click **Open** and select the extracted `monero_academy` folder (the one
  that contains `pubspec.yaml`).

If Android Studio asks whether to trust the project, click **Trust Project**.

## 7. Download the packages

Android Studio usually shows a banner **"Pub get has not been run"**: click
**Get dependencies**. Otherwise open the **Terminal** tab at the bottom and run:

```bash
flutter pub get
```

This downloads `sqflite`, `crypto`, `provider`, `intl`, `path` and
`material_ui`.

## 8. Choose a device

### Option A: Android emulator

1. Open **Device Manager** (right sidebar, phone icon, or
   **View › Tool Windows › Device Manager**).
2. Click **+** › **Create Virtual Device**.
3. Pick a phone (e.g. **Pixel 8**), **Next**.
4. Pick a recent system image (API 34 or newer). Click the download icon next
   to it if needed, then **Next › Finish**.
5. Press the **▶** next to the new device to start it.

Tip: if the emulator is very slow on Windows, make sure virtualization is
enabled in your BIOS and that **Windows Hypervisor Platform** is turned on in
*Turn Windows features on or off*.

### Option B: Your Android phone

1. On the phone: **Settings › About phone**, tap **Build number** 7 times to
   enable Developer options.
2. **Settings › System › Developer options**: turn on **USB debugging**.
3. Plug the phone in with a USB cable and accept the "Allow USB debugging?"
   prompt on the phone.
4. Run `flutter devices` in the terminal: your phone should be listed.

On Windows, some phones need the manufacturer's USB driver.

## 9. Run the app

1. In the toolbar at the top, pick your emulator or phone in the **device
   selector**.
2. Make sure the run configuration next to it is **main.dart**. (If it isn't
   there: **Run › Edit Configurations… › + › Flutter**, set *Dart entrypoint*
   to `lib/main.dart`.)
3. Click the green **Run ▶** button (or `Shift+F10`).

The first build takes several minutes because Gradle downloads its
dependencies. Later builds are much faster.

While the app runs:

- **Hot reload** (lightning icon, or save a file) applies UI changes in about a
  second.
- **Hot restart** (circular arrow) restarts the app while keeping the database.
- Logs appear in the **Run** tab.

From the terminal, the equivalent is `flutter run`.

## 10. Try the app

Walk through the five checks from the specification:

| Feature | What to do | Expected |
| --- | --- | --- |
| Lessons and search | **Leçons** tab, type `hach` | Only "Fonctions de hachage" stays |
| Quiz and unlocking | Open lesson 1, **Passer le quiz** | 70 % or more unlocks lesson 2. Passing all 8 unlocks the lab |
| Progress | Close and reopen the app | Scores and completed lessons are still there |
| Mining | **Laboratoire** tab, **Démarrer** | Counters move smoothly. **Arrêter** freezes them |
| Rewards | **Historique** tab | Each block adds 0.6 XMR. Swipe a block left to delete it |

Tip for a quick demo: set the difficulty to 3 or 4 in the lab. Difficulty 6
can take several minutes per block on a phone.

To start over: **Historique** tab, **⋮** menu, **Réinitialiser toute la
progression**.

## 11. Build the APK (for the submission)

In the terminal:

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`. Copy it
to a phone and open it to install (allow "install unknown apps" when asked).
The release build is signed with the debug key, which is fine for a school
project.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `flutter` is not recognized | Path not set, or the terminal was opened before you changed it. Open a new terminal, or restart Android Studio |
| `flutter doctor`: cmdline-tools component is missing | Step 4.3: install **Android SDK Command-line Tools** |
| `flutter doctor`: Android license status unknown | Run `flutter doctor --android-licenses` and accept all |
| "No devices found" / device selector empty | Start the emulator first, or check USB debugging and the cable. Run `flutter devices` |
| Red errors on every `import` in the editor | Dependencies not downloaded: run `flutter pub get` |
| `package:material_ui` not found | Your Flutter is older than 3.47. Run `flutter upgrade` |
| Gradle build fails on the first run | Check your internet connection, then **File › Invalidate Caches… › Invalidate and Restart**, or run `flutter clean` and `flutter pub get` |
| Emulator very slow or won't start | Enable virtualization (BIOS) and Windows Hypervisor Platform. Use an x86_64 image |
| App stuck on a white screen after a database change | Uninstall the app from the device (this deletes its SQLite database) and run again |
