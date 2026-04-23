# Task Manager (Flutter and Back4App)

This is a cross-platform **task manager** that uses **Back4App (Parse Server)** for authentication, CRUD on tasks, and real-time list updates. It is suitable for a course project that requires a BaaS, student email sign-in, and a short end-to-end demo (login, create, update, delete, logout).

**Tech stack:** Flutter (Dart), [parse_server_sdk_flutter](https://pub.dev/packages/parse_server_sdk_flutter) (Back4App-compatible), Riverpod, go_router. Real-time behavior uses Parse **LiveQuery** (WebSocket).

**Prerequisites**

- Flutter SDK in the `pubspec` range (`>=3.5.0-47.0.dev <4.0.0` as declared).
- A [Back4App](https://www.back4app.com) account and a new Parse app.
- A device or emulator for the platforms you need (the project is generated for Android, iOS, web, and desktop; focus on the platforms you will demo).

**Quick start (local)**

1. Clone the repository and open a terminal in the project root.
2. Configure keys before running. The app bundles [config/app.env.example](config/app.env.example) (empty) and applies `--dart-define` overrides. Example: `flutter run --dart-define=BACK4APP_APP_ID=YOUR_APP_ID --dart-define=BACK4APP_CLIENT_KEY=YOUR_KEY --dart-define=BACK4APP_SERVER_URL=https://parseapi.back4app.com --dart-define=BACK4APP_LIVE_QUERY_URL=wss://parseapi.back4app.com` (use your real values from the Back4App dashboard). **Never** commit real keys. Local `config/app.env` is gitignored; do not add key files to Git.
3. In the Back4App **Dashboard** (see **Back4App one-time setup** below), create the `Task` class, permissions, and enable LiveQuery.
4. Run `flutter pub get`, then `flutter run` (or open the project in an IDE and run a target such as `chrome` or a mobile emulator).
5. Register or sign in with a WILP student address ending in `@wilp.bits-pilani.ac.in`, then add and manage tasks; sign out from the app bar when finished.

**Tests and analysis**

```sh
flutter test
flutter analyze
```

**Back4App one-time setup**

1. **App keys:** In the Back4App dashboard, open your app, then **App settings** and copy **App ID** and **Client key**. The **server URL** is usually `https://parseapi.back4app.com` and the **Live Query** URL is usually `wss://parseapi.back4app.com` (confirm the exact value shown for your app).
2. **Database (class `Task`):** Create a class named `Task` (case-sensitive) with at least: `title` (String), `description` (String), and `user` (Pointer, target class `_User`). The app also writes an `ACL` per object so that only the owning user can read and update their rows.
3. **Class permissions:** For `Task`, under **class-level** permissions, restrict public access as appropriate: only **authenticated** users should create, find, update, and delete tasks for their own data. Adjust so anonymous clients cannot list all tasks.
4. **LiveQuery:** In **App settings** (or Server / LiveQuery settings on your plan), enable **LiveQuery** for the `Task` class.
5. **User authentication:** The app uses Parse email/username flows; username is set to the WILP email so it stays unique. Encourage a strong password on the client (minimum length is enforced in code; align with your course policy).

**Architecture (high level)**

```mermaid
flowchart TB
  subgraph ui [Presentation]
    Login[Login and Register]
    TaskList[Task list and forms]
  end
  subgraph app [Application and domain]
    AuthRepo[AuthRepository]
    TaskRepo[TaskRepository]
    Email[StudentEmail validation]
  end
  subgraph infra [Infrastructure]
    ParseAuth[ParseAuthRepository]
    ParseTask[ParseTaskRepository with LiveQuery]
  end
  ui --> AuthRepo
  ui --> TaskRepo
  AuthRepo --> ParseAuth
  TaskRepo --> ParseTask
  ui --> Email
  ParseAuth --> P[Parse API]
  ParseTask --> P
  ParseTask --> LQ[LiveQuery WebSocket]
```

**UI flow**

- App starts, loads `config/app.env.example` (with possible `--dart-define` overrides) and initializes Parse. If required keys are missing, a small error screen explains what to set.
- If a session is restored, routing opens the **Tasks** list; otherwise **Sign in** is shown.
- **Register** and **Sign in** validate the email domain (`@wilp.bits-pilani.ac.in`) before any network call to Parse.
- **Tasks** lists the current user’s `Task` rows, updates the list in real time via LiveQuery, and supports add, edit, and delete. **Sign out** clears the Parse session and returns to the sign-in screen.

**Configuration notes**

- The only committed env file is [config/app.env.example](config/app.env.example) (placeholders). Set keys with `flutter run` / `flutter build` and `--dart-define=...` for all four variables, or keep secrets only on your machine outside Git. See [.gitignore](.gitignore).
- For production publishing, keep real keys in CI or secret stores, not the repository. See [.gitignore](.gitignore) for paths that should stay local.

**Course deliverables (checklist)**

- **Short video (about two minutes):** Record sign in or register (with a valid WILP-format email), create a task, edit a task, delete a task, then sign out. No sensitive keys should appear on screen; blur or use a test account if needed.
- **Code repository:** This repository, with a clean README, plus screenshots in your report or a `screenshots` folder (optional) showing login, task list, and a task form.
- **Slideshow:** Cover problem statement, BaaS choice, data model (user and `Task` class and ACL idea), how LiveQuery is used, security and validation (student email, permissions), and what you learned.
- **Platform submission (e.g. Taxila):** Follow your course instructions to upload the video link, repository link, and PPT. Confirm deadlines and file naming on the official portal.

**Common issues**

- **Parse initialize or LiveQuery errors:** Verify the server and LiveQuery URLs, that LiveQuery is enabled, and that your `dart-define` or local env values have no extra quotes or spaces.
- **401 or `Task` not found:** Check class name `Task`, field names, and that the `user` pointer is set. Confirm class-level permissions and row ACLs allow the signed-in user to read their own objects.
- **List does not update in real time:** Ensure the LiveQuery server URL is correct, that the device has network access, and that the subscription is active while the task screen is open (the list provider disposes the subscription when you leave the screen to save resources).

**Suggested video storyboard (about 120 seconds)**

- 0:00 to 0:20 — Open the app, show the sign-in screen, explain WILP email only.
- 0:20 to 0:45 — Register or sign in, land on the task list.
- 0:45 to 1:15 — Add a task, open it, change title or description, save, then delete a task and confirm the list and real-time list behavior if visible.
- 1:15 to 2:00 — Sign out and show that the sign-in screen returns; end with a one-line summary of the stack (Flutter plus Back4App).

**PPT outline (suggested eight slides)**

1. Title, your name, course, and WILP task manager scope.
2. Why BaaS (no custom server) and short comparison with alternatives you considered.
3. **Architecture** diagram: Flutter UI, repositories, Parse, LiveQuery.
4. **Data model** sketch: Parse `_User` and custom `Task` (fields and pointer to user).
5. **Security and validation:** WILP email pattern, class permissions, and ACLs on new tasks.
6. **Screens** (one or two) from the app (login, task list, editor).
7. **LiveQuery:** what updates without full refresh, and one limitation (network, or subscription lifetime).
8. Conclusion: learnings, trade-offs, and next steps (e.g. email verification, Cloud Code for server-side email checks).
