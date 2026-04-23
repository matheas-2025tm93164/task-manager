# Task Manager

Task Manager is a cross-platform app for WILP students: sign in with your institute email, manage a personal **task** list in the cloud, and see list changes update in real time. It is built for **Back4App (Parse Server)**: there is no custom backend; authentication, data, and real-time events use the Parse API and **LiveQuery** (WebSocket).

**Tech stack:** Flutter (Dart), [parse_server_sdk_flutter](https://pub.dev/packages/parse_server_sdk_flutter) (Back4App-compatible), [Riverpod](https://riverpod.dev/), [go_router](https://pub.dev/packages/go_router), [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) for local env loading with optional `dart-define` overrides.

**Prerequisites**

- Flutter SDK compatible with the range in [pubspec.yaml](pubspec.yaml) (`>=3.5.0-47.0.dev <4.0.0` as of this project).
- A [Back4App](https://www.back4app.com) app with Parse **App ID**, **Client key**, server URL, and **LiveQuery** WebSocket URL (from the Back4App dashboard).
- A device, emulator, or browser for the target you build (this template includes Android, iOS, web, Windows, macOS, and Linux).

**Quick start**

1. Clone the repository and open a terminal in the project root.
2. Configure keys before running. The app loads a bundled template file and merges `--dart-define` values when present. Example:
  `flutter run --dart-define=BACK4APP_APP_ID=YOUR_APP_ID --dart-define=BACK4APP_CLIENT_KEY=YOUR_KEY --dart-define=BACK4APP_SERVER_URL=https://parseapi.back4app.com --dart-define=BACK4APP_LIVE_QUERY_URL=wss://parseapi.back4app.com`  
   (Use the exact values for your app.) **Do not** commit real keys. Local `config/app.env` (if you use it) is gitignored; use [.gitignore](.gitignore) to confirm what must stay out of the repository.
3. Complete the **Back4App one-time setup** (below): create the `Task` class, permissions, and enable LiveQuery.
4. Run `flutter pub get`, then `flutter run` (or a specific device, e.g. `flutter run -d chrome`).
5. Open the app, **register** or **sign in** with a WILP address in `@wilp.bits-pilani.ac.in`, then work with tasks. Use **Sign out** in the app bar when you are done.

**Tests and analysis**

```sh
flutter test
flutter analyze
```

---

## What the app does (content)

- **Branding and shell:** The sign-in and register flows use a simple branded layout (app name, WILP-only copy, form card) with validation messages before the server is called.
- **Authentication:** Register creates a Parse user; username is the WILP email. Sign in restores a session. The email field is restricted to the WILP domain; password rules are enforced on the client (and should align with your own policy and Parse settings).
- **Session handling:** A stored session can reopen the app directly to the task list. If the session is invalid (for example a revoked token), the app signs the user out and returns to the sign-in screen. Sign out explicitly clears the session and routes back to sign-in.
- **Tasks:** Each **task** has a **title** and **description**. Tasks belong to the signed-in user (Parse `user` pointer) and are protected with an ACL so only the owner can read and update that row. The list is ordered for display in the app.
- **Real time:** While the task list screen is open, the app subscribes to LiveQuery for `Task` so creates, updates, and deletes (from this device or elsewhere) can refresh the list without a full manual reload.
- **User interface:** A task list with an add action (FAB and empty state), tappable cards to open an editor, save and delete, and optional confirmation for destructive actions (delete, sign out) as implemented in the code.

---

## End-to-end flow (how to use the app)

1. **Start:** The app loads configuration. If a required key is missing, a short **configuration error** screen explains that the four Back4App values must be set (file or `dart-define`).
2. **Cold start, no valid session:** Routing shows **Sign in** (WILP email, password, link to **Register**).
3. **Register (first time):** The user opens **Create account**, enters a WILP email and password, confirms the password, and submits. On success, the app marks the user logged in and moves to the task list.
4. **Sign in (returning user):** The user enters the same WILP email and password, submits, and on success sees the **My tasks** screen.
5. **Task list:** The app bar shows **Task Manager** / **My tasks** and a **Sign out** action. The body lists **task cards** (or an empty state with an add affordance). LiveQuery is active for this list while the screen is in use.
6. **Add a task:** The user opens the add action, enters a title and description, and saves. The new task appears in the list (and may update from LiveQuery for other clients).
7. **Edit a task:** The user taps a task, changes fields in the editor, and saves. The list updates.
8. **Delete a task:** From the editor, the user removes a task (with confirmation where the UI provides it). The list updates and LiveQuery can reflect the change.
9. **Sign out:** The user confirms as needed, the Parse session is cleared, and the app returns to **Sign in**.
10. **Invalid or expired session:** If the backend reports an invalid session, the app clears local session state and sends the user back to the sign-in flow to authenticate again.

---

## Screenshots (add your own images)

Replace the paths below with files you place in the project (for example under `docs/screenshots/`). The markdown uses placeholder filenames so the links are ready once you add the files.


| Step                      | Placeholder file (you replace or create)        |
| ------------------------- | ----------------------------------------------- |
| Sign in                   | `docs/screenshots/login_screen.png`             |
| Sign in with error        | `docs/screenshots/login_screen_error_state.png` |
| Create account / Register | `docs/screenshots/signup_screen.png`            |
| Empty list                | `docs/screenshots/empty_list_view.png`          |
| My tasks (list)           | `docs/screenshots/task_list_view.png`           |
| Add or edit task (sheet)  | `docs/screenshots/add_or_edit_task.png`         |
| Delete confirmation       | `docs/screenshots/delete_task_confirmation.png` |
| Logout confirmation       | `docs/screenshots/logout_confirmation.png`      |


**Inline example (uncomment or duplicate after you add the image file):**

```markdown
![Sign in screen](docs/screenshots/PLACEHOLDER-sign-in.png)
![Task list](docs/screenshots/PLACEHOLDER-task-list.png)
```

**Complexity and design (application layer):** The UI uses repositories (`AuthRepository`, `TaskRepository`) and domain types (for example WILP **StudentEmail**). Parse and LiveQuery live in the infrastructure layer. Routing uses **go_router** and an auth `ChangeNotifier` so unauthenticated users cannot open the task route.

---

**Back4App one-time setup**

1. **App keys:** In the Back4App dashboard, open your app, then **App settings**, and copy **App ID** and **Client key**. The **server URL** is usually `https://parseapi.back4app.com` and the **Live Query** URL is usually `wss://parseapi.back4app.com` (confirm the exact value shown for your app).
2. **Database (class `Task`):** Create a class named `Task` (case-sensitive) with at least: `title` (String), `description` (String), and `user` (Pointer, target class `_User`). The app also writes an **ACL** on each object so that only the owning user can read and update their rows.
3. **Class permissions:** For `Task`, under class-level permissions, ensure only **authenticated** users can create, find, update, and delete in a way that still scopes data to the user (and does not allow anonymous full-table reads). Tune to your course or production policy.
4. **LiveQuery:** Enable **LiveQuery** for the `Task` class in your app or server settings.
5. **Users:** The client sets username to the WILP email. Align password policy with your Parse app settings and course requirements.

**Architecture (high level)**

```mermaid
flowchart TB
  subgraph ui [Presentation]
    Login[Login and Register]
    TaskList[Task list and task editor]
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



**Configuration notes**

- The template committed for env keys is [config/app.env.example](config/app.env.example). In builds and CI, prefer `--dart-define=...` for all four variables, or a local, untracked `config/app.env` that is never committed.
- For release or store builds, do not check in keystores, tokens, or production keys. Use your CI secret store or `dart-define` injection from a protected environment.

**Common issues**

- **Configuration / Parse init errors:** Confirm all four `BACK4APP_`* values, with no extra quotes or stray spaces, and that URLs match the dashboard.
- **401, permission denied, or missing tasks:** Check that the `Task` class and field names match what the app expects, that the `user` pointer is set on new rows, and that class- and object-level security allow the signed-in user to see only their data.
- **List does not update in real time:** Check the LiveQuery URL, that LiveQuery is enabled for `Task`, network access (for example the Android `INTERNET` permission), and that you remain on the task list screen (the subscription is tied to that screen so it is disposed when you leave).

