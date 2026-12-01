# CivicVoice

Speak a civic problem in Tamil, Tanglish or English, follow it while an official works on it, and confirm that it is really fixed. A hackathon prototype.

**Live demo:** https://civicvoice-illp.onrender.com (use made-up data; the first request can be slow)

## Features

- **Dictation with [Wispr Flow](https://wisprflow.ai):** speak into any text field on the phone. The app uses no Wispr API and needs no key.
- **Rule-based reading of the complaint** (keywords, not AI): category, department, duration, priority and location, asking for the location when it is missing.
- **Original words kept** exactly as typed or dictated, next to an English summary.
- **Official dashboard:** counts, assignment, status changes, resolution remarks and history.
- **Citizen confirmation:** a Tamil or English notification, read aloud when opened, with Yes (verified) or No (reopened).
- **Optional password** for the official side.

Status flow: `NEW → ASSIGNED → IN_PROGRESS → RESOLVED → CITIZEN_VERIFIED`. If the citizen says it is not fixed, it returns to `IN_PROGRESS`.

## Run with Docker (one command)

```bash
git clone https://github.com/SHYAMSUNDAR2396/CivicVoice.git
cd CivicVoice
docker compose up --build
```

Open http://localhost:3000. One container serves the web app and the API. No secret keys and no `.env` file are needed. The first build downloads the Flutter image, so it takes several minutes.

Wispr Flow dictation is meant for the Android app; in a desktop browser, type the complaint.

## Configuration

All optional. See `.env.example`.

| Variable | Purpose | Default |
|---|---|---|
| `OFFICIAL_PASSWORD` | Password for the official screens and actions (letters and numbers) | none, no prompt |
| `DATABASE_URL` | SQLite location | `sqlite:////data/civicvoice.db` in Docker, `sqlite:///./civicvoice.db` locally |
| `PORT` | Port inside the container, set by hosts such as Render | `3000` |
| `API_BASE_URL` | Flutter build setting (`--dart-define`): where the app finds the API | `/api` on web, `http://10.0.2.2:8000/api` on Android |

## Project layout

| Path | Contents |
|---|---|
| `backend/` | FastAPI, SQLAlchemy, SQLite ([API notes](backend/README.md)) |
| `mobile/` | Flutter app: Android and web |
| `design/` | Screen designs made before development |
| `Dockerfile`, `docker-compose.yml` | Build and run the web app with the API |

## Local development

Needs Python 3.12, Flutter (Dart 3.10.8+), the Android SDK, and an Android phone or emulator.

```bash
cd backend
python3.12 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000
```

`curl http://127.0.0.1:8000/api/health` returns `{"status":"ok"}`.

In a second terminal, run the app one of these ways:

```bash
cd mobile
flutter pub get

# Phone over USB (repeat adb reverse after replugging)
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api

# Phone on the same Wi-Fi
flutter run --dart-define=API_BASE_URL=http://<computer-ip>:8000/api

# Android emulator
flutter run
```

On macOS, `adb` is usually at `~/Library/Android/sdk/platform-tools/adb`.

To reset local data, stop the backend, delete `backend/civicvoice.db` and start it again.

## Host on Render

1. In Render, choose **New > Web Service** and pick this repository, branch `main`.
2. Language **Docker**; leave the build and start commands empty.
3. Add the `OFFICIAL_PASSWORD` environment variable. Never commit it.
4. Deploy, then open the `https://<name>.onrender.com` address.

Android APK for a hosted server (output: `mobile/build/app/outputs/flutter-apk/app-release.apk`):

```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://<name>.onrender.com/api
```

On Render the app requests its own `/api/health` every 10 minutes to avoid idling. This cannot wake a stopped service. On the free plan, saved complaints are lost on restart or redeploy.

## Demo (about 3 minutes)

1. Choose **Citizen** and set the reply language to தமிழ்.
2. **Report a Problem**, then dictate or type: "Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu."
3. The app finds Garbage Collection, Sanitation, 3 days, High, and asks for the location. Enter "Chromepet Gandhi Street" and submit.
4. Switch role to **Government Official** (password if set) and open the complaint.
5. Assign an officer, **Start work**, add remarks, **Mark Resolved**.
6. Switch back to **Citizen**, open **My Complaints**, hear the notification and confirm.

A timed video script is in [DEMO_VIDEO_SCRIPT.md](DEMO_VIDEO_SCRIPT.md).

## Tests

```bash
(cd backend && .venv/bin/pytest -q)
(cd mobile && flutter analyze && flutter test)
```

## Known limitations

- No user accounts. Roles are a demo `X-Demo-Role` header. `OFFICIAL_PASSWORD` is one shared password with no attempt limit.
- Anyone can read every complaint, including through "My Complaints".
- CORS is open, and local runs use plain HTTP. Not suitable for real personal data.
- The app has no speech recognition of its own; Tamil and Tanglish dictation depend on Wispr Flow.
- The Tamil voice needs a Tamil text-to-speech voice on the device. Without it the message is shown as text.
- Unfamiliar wording can land in "Other"; category, duration and priority cannot be edited by hand.
- Location detection handles only simple English forms. "Chromepet, Gandhi Street" is read as "Chromepet", so check it on the review screen.
- Retrying a submit that timed out after saving creates a duplicate.
- Free text (descriptions, places, remarks, officer names) is not translated.
- The officer list is fixed, and there are no push notifications.
