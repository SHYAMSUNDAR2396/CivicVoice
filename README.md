# CivicVoice

Hackathon prototype: a citizen reports a civic problem in Tamil, Tanglish or English, an official works on it, the citizen confirms the fix.

- `backend/`: FastAPI + SQLite (API notes in [backend/README.md](backend/README.md))
- `mobile/`: Flutter app (Android, plus the web build used by Docker)

## Run with Docker (one command)

```bash
docker compose up --build
```

Then open http://localhost:3000. The container serves the web build of the app and the API (`/api`) on that port.
No secret keys and no `.env` file are needed; see `.env.example` for the one optional variable.
The first build downloads the Flutter image, so it takes several minutes.
Wispr Flow dictation is for the Android app; in the browser, type the complaint.

## Host it online (Render)

1. Sign in at https://render.com with GitHub.
2. **New > Web Service**, pick the `CivicVoice` repository, branch `main`.
3. Language: **Docker** (it uses the `Dockerfile`; leave build and start commands empty). Instance type: **Free**.
4. Environment variables: add `OFFICIAL_PASSWORD` with a password of your choice (letters and numbers). Never commit it.
5. Optional: set the health check path to `/api/health`. Deploy; the first build takes several minutes.
6. Open the `https://<name>.onrender.com` address Render shows.

Android APK for the hosted app:

```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://<name>.onrender.com/api
```

The file is `mobile/build/app/outputs/flutter-apk/app-release.apk`.

On Render the app pings its own `/api/health` every 10 minutes to avoid idling (it cannot wake a service that is already stopped). The free service can still restart (the first request is then slow) and saved complaints are lost on restart or redeploy.

## Setup (once)

Needs Python 3.12, Flutter (Dart 3.10.8+), the Android SDK, and an Android phone or emulator. For dictation, install Wispr Flow on the phone.

```bash
cd ~/Documents/CivicVoice/backend
python3.12 -m venv .venv
.venv/bin/pip install -r requirements.txt

cd ../mobile
flutter pub get
```

## Run backend and app together

**Terminal 1, backend** (leave it running):

```bash
cd ~/Documents/CivicVoice/backend
.venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Check: `curl http://127.0.0.1:8000/api/health` returns `{"status":"ok"}`. Restart it after changing backend code (or add `--reload`).

**Terminal 2, app.** Pick one option.

### A. Phone over USB (recommended for the demo)

Enable USB debugging on the phone, plug it in, then:

```bash
cd ~/Documents/CivicVoice/mobile
~/Library/Android/sdk/platform-tools/adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

Run `adb reverse` again after every replug or reboot.

### B. Phone over Wi-Fi

Phone and Mac on the same network:

```bash
cd ~/Documents/CivicVoice/mobile
flutter run --dart-define=API_BASE_URL=http://$(ipconfig getifaddr en0):8000/api
```

First open `http://<mac-ip>:8000/api/health` in the phone's browser. If it fails, check the macOS firewall; venue Wi-Fi often blocks device-to-device traffic, so use USB.

### C. Android emulator

`10.0.2.2` (the host machine) is the default:

```bash
cd ~/Documents/CivicVoice/mobile
flutter run
```

With more than one device attached, add `-d <id>` (see `flutter devices`).

## Reset demo data

Stop the backend (Ctrl+C), then:

```bash
cd ~/Documents/CivicVoice/backend
mv civicvoice.db civicvoice.db.bak   # or rm to discard
```

Start the backend again; it creates an empty database and numbering restarts at `-001`. To rehearse without touching the demo data, start it with `DATABASE_URL=sqlite:////tmp/rehearsal.db`.

## Demo script (about 3 minutes)

**Citizen**
1. Open CivicVoice, choose Citizen, set the reply language to தமிழ்.
2. Report a Problem. Dictate with Wispr Flow (or type): "Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu."
3. Point out: Garbage Collection, Sanitation, 3 days, High, and that the location is asked for. Enter "Chromepet Gandhi Street".
4. Continue, Submit. Show the reference number.

**Official**

5. Back to home, Switch role, Government Official. Open the new complaint.
6. Show the citizen's original words next to the English details.
7. Assign Ravi Kumar, Start work, enter remarks, Mark Resolved. Remarks in Tamil are read by the Tamil voice.

**Citizen**

8. Switch role, Citizen, My Complaints, open it. The Tamil notification plays.
9. Tap "ஆம், தீர்ந்தது" (Yes). Show the verified status and history.

**If time allows:** resolve a second complaint and tap "இல்லை, இன்னும் தீரவில்லை" (No). It reopens as In Progress.

**Before presenting:** reset data, check Wispr Flow in the text field, check that Tamil text-to-speech plays, turn media volume up.

## Tests

```bash
cd backend && .venv/bin/pytest -q
cd mobile && flutter analyze && flutter test
```

## Known limitations

- No user accounts. Roles are a demo `X-Demo-Role` header. Setting `OFFICIAL_PASSWORD` protects the official screens and actions with one shared password; reading complaints stays open to anyone.
- Every complaint is visible to everyone, including "My Complaints".
- Cleartext HTTP, open CORS. Local demo only.
- Tamil and Tanglish dictation depend on Wispr Flow; the app has no speech recognition of its own.
- Tamil voice needs a Tamil text-to-speech voice installed on the device. Without it the message is shown as text.
- Classification is keyword rules. Unfamiliar wording can land in "Other", and category, duration and priority cannot be edited by hand.
- Location detection only handles simple English forms; Tamil-script places are always asked for, and "Chromepet, Gandhi Street" is picked up as just "Chromepet". Check it on the review screen.
- If a submit times out after the server saved it, retrying creates a duplicate.
- Free text (description, location, officer remarks, officer names) is not translated.
- Officer list is fixed. No push notifications: the citizen sees updates on opening or refreshing a screen.
# CivicVoice
