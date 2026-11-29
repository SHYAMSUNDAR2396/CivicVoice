# CivicVoice --- Flutter Implementation Guide

A half-day hackathon implementation plan using **Flutter + FastAPI +
SQLite**, with **Claude Code** as the development partner and an
**Android phone** as the demo device.

------------------------------------------------------------------------

## 1. Recommended technology stack

  Layer                Technology
  -------------------- ---------------------------------------
  Mobile application   Flutter + Dart
  State management     Provider
  Navigation           go_router
  Backend              Python + FastAPI
  Database             SQLite + SQLAlchemy
  API communication    Dio
  Text-to-speech       flutter_tts
  Local preferences    shared_preferences
  Voice dictation      Wispr Flow Android floating dictation

### How Wispr Flow fits in

Wispr Flow is an external Android dictation application. The citizen
focuses a text field in CivicVoice and invokes the Wispr Flow floating
bubble. Dictated text is inserted into the field.

-   Do not claim that CivicVoice embeds Wispr Flow or uses a Wispr Flow
    SDK/API.
-   Keep keyboard typing available as a fallback.
-   Support Tamil, English, and Tanglish text input.
-   Let citizens choose Tamil or English for responses.
-   Tanglish recognition quality depends on the dictation system and
    should be tested on the demo device.

------------------------------------------------------------------------

## 2. Prerequisites

Install:

-   Flutter SDK
-   Android Studio and Android SDK
-   Python 3.11+
-   Git
-   Claude Code
-   Wispr Flow on the Android demo phone

Check the installations:

``` bash
flutter doctor
flutter --version
dart --version
python --version
git --version
claude --version
```

Enable USB debugging on the Android phone if using a physical device.
Alternatively, configure an Android emulator.

------------------------------------------------------------------------

## 3. Create the project

``` bash
mkdir civicvoice
cd civicvoice
git init

flutter create mobile
mkdir backend
```

Install Flutter dependencies:

``` bash
cd mobile

flutter pub add provider
flutter pub add go_router
flutter pub add dio
flutter pub add shared_preferences
flutter pub add flutter_tts

cd ..
```

Set up the FastAPI backend:

``` bash
cd backend
python -m venv .venv
```

Activate the virtual environment.

**Windows PowerShell:**

``` powershell
.venv\Scripts\Activate.ps1
```

**macOS / Linux:**

``` bash
source .venv/bin/activate
```

Install backend dependencies:

``` bash
pip install fastapi "uvicorn[standard]" sqlalchemy pydantic
pip freeze > requirements.txt

cd ..
```

------------------------------------------------------------------------

## 4. Recommended project structure

``` text
civicvoice/
├── mobile/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── providers/
│   │   ├── widgets/
│   │   └── utils/
│   └── pubspec.yaml
│
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── database.py
│   │   ├── models.py
│   │   ├── schemas.py
│   │   ├── routes/
│   │   └── services/
│   └── requirements.txt
│
└── README.md
```

------------------------------------------------------------------------

## 5. Start Claude Code

From the project root:

``` bash
cd civicvoice
claude
```

Give Claude the following prompts **one at a time and in order**. After
each phase, run the app or tests, fix errors, and only then move to the
next phase.

------------------------------------------------------------------------

# Claude prompts

## Master prompt --- Project instructions

Paste this first. It establishes the architecture and rules Claude
should follow throughout development.

``` text
# CivicVoice — Project Instructions

Act as a senior Flutter and Python full-stack engineer. Help me build CivicVoice, a voice-first civic grievance reporting and resolution application for a hackathon.

## Project objective

Build a working Android application that lets citizens report public infrastructure and civic service problems using voice dictation, and lets government officials manage and resolve those complaints.

## Technology

- Mobile: Flutter and Dart
- State management: Provider
- Navigation: go_router
- API client: Dio
- Backend: Python FastAPI
- Database: SQLite with SQLAlchemy
- Text-to-speech: flutter_tts
- Preferences: shared_preferences
- Voice dictation: external Wispr Flow Android floating bubble

## Language requirements

- Citizens can enter complaints in Tamil, English, or Tanglish.
- Citizens can select Tamil or English as their preferred response language.
- The official dashboard must display structured complaint details in English.
- Preserve the citizen's original transcript.
- Do not claim to have a Wispr Flow SDK or API. The user will invoke Wispr Flow's floating dictation bubble while a Flutter text field is focused.
- Provide normal keyboard input as a fallback.
- Use flutter_tts for spoken notifications, with visible text fallback if a device voice is unavailable.

## Application roles

The app has two demo roles:
1. Citizen
2. Government Official

Use a simple role-selection screen or demo login. Do not implement real government authentication.

## Main citizen journey

1. Citizen opens the app.
2. Selects Tamil or English for responses.
3. Enters a complaint using Wispr Flow dictation or typing.
4. App extracts the complaint category, description, duration, and location where possible.
5. If location is missing, ask the citizen to provide it.
6. Show a complaint confirmation screen.
7. Citizen submits the complaint.
8. App generates a complaint reference number.
9. Citizen can view complaint status and updates.
10. Citizen receives a spoken or written resolution notification.
11. Citizen can confirm resolution or report that the issue remains unresolved.

## Main official journey

1. Official opens the dashboard.
2. Views complaint statistics and complaint list.
3. Opens a complaint to see original transcript and structured details.
4. Assigns an officer.
5. Updates status to In Progress.
6. Marks the complaint Resolved and enters resolution remarks.
7. Citizen can verify or reject the resolution.

## Complaint statuses

NEW → ASSIGNED → IN_PROGRESS → RESOLVED → CITIZEN_VERIFIED

If the citizen rejects the resolution, reopen the complaint as IN_PROGRESS.

## Demo scenario

A citizen reports:

"Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu."

Expected extracted information:
- Category: Garbage Collection
- Duration: 3 days
- Location: Ask the citizen if not provided
- Department: Sanitation
- Priority: Normal or High based on clear rules

The citizen provides: "Chromepet Gandhi Street."

The official assigns the complaint to Ravi Kumar, changes the status to In Progress, then Resolved with remarks. The citizen receives a Tamil notification and verifies the resolution.

## Engineering rules

- Build incrementally, phase by phase.
- Do not generate the entire application in one step.
- Inspect the existing project before changing files.
- Preserve working code when adding features.
- Use reusable widgets and clear separation of concerns.
- Keep API calls out of UI widgets.
- Use Provider for shared application state.
- Use environment/configuration-based API URLs, not hardcoded localhost assumptions throughout the app.
- Validate inputs and handle loading, empty, and error states.
- Keep the app usable on Android phones with large, accessible buttons and readable text.
- Use a consistent, polished civic-tech design.
- Do not add features outside the hackathon scope.
- Do not use fake success messages for failed API requests.
- Add simple tests for important backend logic and Flutter functionality.
- After each phase, list the files created or modified, commands to run, and any issues that remain.

This is a half-day hackathon prototype. Prioritize a complete working end-to-end journey over advanced features.

Acknowledge these instructions. Wait for my Phase 1 prompt before implementing.
```

## Phase 1 --- Backend and database

``` text
# PHASE 1 — Build CivicVoice Backend

Now implement the FastAPI backend for CivicVoice.

First inspect the existing project. Implement the backend inside the backend/ directory.

## Requirements

1. Create a FastAPI application.
2. Configure SQLite using SQLAlchemy.
3. Automatically create database tables on startup.
4. Use Pydantic schemas for request validation and responses.
5. Organize routes and business logic into separate files.

## Database models

### Complaint
- id
- complaint_number
- original_transcript
- normalised_description
- category
- location
- duration
- department
- priority
- assigned_officer
- status
- resolution_remarks
- citizen_verified
- preferred_language
- created_at
- updated_at

### ComplaintUpdate
- id
- complaint_id
- old_status
- new_status
- remarks
- updated_by
- created_at

## API endpoints

- GET /api/health
- POST /api/complaints
- GET /api/complaints
- GET /api/complaints/{id}
- GET /api/complaints/{id}/history
- PATCH /api/complaints/{id}/assign
- PATCH /api/complaints/{id}/status
- PATCH /api/complaints/{id}/verify
- GET /api/dashboard/stats

## Functional requirements

- Generate unique complaint references such as CV-2026-001.
- Save the original transcript exactly as received.
- Implement simple rule-based complaint classification for categories such as garbage collection, road damage, water supply, drainage, and streetlights.
- Extract location and duration when reasonably possible. Do not invent missing information.
- If information is missing, return it as null so the Flutter app can ask the citizen.
- Default department based on complaint category.
- Support complaint assignment and status updates.
- Save every status change in ComplaintUpdate.
- Reject invalid status transitions.
- If a citizen rejects a resolution, reopen the complaint as IN_PROGRESS and record the event.
- Include simple demo role handling; do not build real authentication.

## Deliverables

- Working backend source code.
- requirements.txt.
- README with run instructions.
- Basic API tests.
- Clear error responses.

Do not implement the Flutter app yet.

When finished:
1. Run the backend.
2. Test every endpoint.
3. Fix errors.
4. Show me the API request and response examples.
5. Tell me exactly how to proceed to Phase 2.
```

Run the backend:

``` bash
cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Test the API documentation at:

`http://127.0.0.1:8000/docs`

## Phase 2 --- Flutter foundation and citizen screens

``` text
# PHASE 2 — Flutter Foundation and Citizen Experience

Now implement the Flutter mobile application inside the existing mobile/ directory.

First inspect the current Flutter project and the backend API contract from Phase 1. Do not modify or rewrite the backend unless a genuine integration issue requires it.

## App foundation

Implement:
- App theme and reusable design system.
- Provider-based state management.
- go_router navigation.
- Dio API service.
- Shared configuration for the backend base URL.
- Loading, empty, and error states.
- Role selection screen: Citizen or Government Official.

## Design direction

Create a polished civic-tech interface:
- Deep navy, teal, white, and light neutral backgrounds.
- Clean cards and subtle shadows.
- Large readable typography.
- Large touch targets.
- Simple navigation.
- Accessible layout for elderly and low digital-literacy users.

Do not make the interface look like a generic admin template.

## Citizen screens

### 1. Citizen Home
- Welcome message.
- Large "Report a Problem" button.
- "My Complaints" button.
- Short explanation of how the process works.
- Language selector for Tamil and English responses.

### 2. Report Complaint
- Large multiline complaint text field.
- Hint explaining that the user can dictate with Wispr Flow or type.
- Submit/Continue button.
- Support Tamil, English, and Tanglish text.
- Do not add a fake in-app microphone that pretends to use Wispr Flow.

### 3. Missing Information
- Display extracted complaint information.
- If location is missing, ask the citizen for it.
- Allow the citizen to correct the description or location.

### 4. Confirmation
Display:
- Complaint category.
- Description.
- Location.
- Duration, if available.
- Department.
- Preferred response language.

Allow the citizen to confirm before submission.

### 5. Complaint Success
- Display the complaint reference number.
- Show a button to view complaint status.

### 6. My Complaints
- Fetch complaints from the backend.
- Display reference number, category, date, and status.
- Open complaint details when tapped.

### 7. Complaint Details
- Display complaint information.
- Display update history.
- Show the latest status.
- If resolved, show resolution remarks and buttons to confirm or reject resolution.

## API integration

Connect to the actual backend endpoints from Phase 1 using Dio.

Do not hardcode demo complaint data when the API is available.

If the backend is unavailable, show a helpful error and retry option.

## Deliverables

- Functional Flutter navigation.
- Citizen screens connected to the API.
- Reusable widgets.
- Proper validation and error handling.
- App should run on Android.

Test the citizen journey from entering a complaint to viewing its registered status.

Do not implement the official dashboard yet.

When finished, list files changed and tell me how to proceed to Phase 3.
```

## Phase 3 --- Government Official dashboard

``` text
# PHASE 3 — Government Official Dashboard

Implement the Government Official experience in the existing Flutter application.

Reuse the existing theme, navigation, API service, and state management. Do not duplicate shared code.

## Official Dashboard

Display:
- Total complaints.
- New complaints.
- In-progress complaints.
- Resolved complaints.

Add a complaint list with:
- Complaint reference number.
- Category.
- Location.
- Date.
- Priority.
- Current status.

Add simple status filters:
- All
- New
- Assigned
- In Progress
- Resolved

## Complaint Detail Screen

When an official opens a complaint, show:
- Complaint reference number.
- Original citizen transcript.
- Structured English description.
- Category.
- Location.
- Duration.
- Department.
- Priority.
- Submission date.
- Current status.
- Complaint history.

## Official actions

1. Assign an officer using a simple officer selector.
2. Change status to In Progress.
3. Mark complaint as Resolved.
4. Require resolution remarks before resolving.
5. Save every change through the backend API.
6. Refresh complaint details after successful updates.

Use a simple demo officer list including Ravi Kumar.

## Important

- Official dashboard information should be displayed in English.
- Do not change the citizen's original transcript.
- Do not show fake dashboard statistics.
- Use actual API responses.
- Handle API errors and loading states.

## Deliverables

A functional official dashboard and complaint management flow.

Test the complete official journey:
New → Assigned → In Progress → Resolved.

When finished, explain how to proceed to Phase 4.
```

## Phase 4 --- Wispr Flow, languages and spoken notifications

``` text
# PHASE 4 — Voice, Languages and Notifications

Implement language preferences and spoken notifications in the existing CivicVoice Flutter app.

## Language support

Support:
- Tamil input.
- English input.
- Tanglish input.
- Tamil responses.
- English responses.

Input language and response language must be independent.

For example, a citizen can dictate in Tanglish and choose to receive notifications in Tamil.

## Wispr Flow integration

Wispr Flow is an external Android dictation application.

Do not assume an SDK, API, or direct integration exists.

Implement a good user experience around it:
- Provide a large, focused multiline text field.
- Show a short instruction: "Tap the text field and use the Wispr Flow floating bubble to dictate."
- Keep keyboard typing available as a fallback.
- Preserve the text inserted into the field.
- Do not overwrite or alter the original transcript.
- Do not pretend to record audio inside CivicVoice.

## Text-to-speech

Use flutter_tts.

Implement:
- Tamil spoken notifications when Tamil is selected.
- English spoken notifications when English is selected.
- A visible notification text even if speech is unavailable.
- A play button to replay a notification.
- Graceful fallback if the selected device voice is not installed.

## Citizen resolution verification

When the official marks a complaint as Resolved:
- Show the resolution remarks to the citizen.
- Provide "Yes, Resolved" and "No, Still Not Resolved" actions.
- Speak the notification in the citizen's preferred language.
- On confirmation, call the verification API.
- On rejection, reopen the complaint through the backend API.
- Refresh the complaint status.

## UI

Make the language selector clear and easy to use.

Use natural Tamil translations for interface messages and notifications. Keep the structured official dashboard in English.

## Deliverables

- Language preference persistence.
- Tamil and English interface messages for key citizen screens.
- TTS notifications.
- Resolution verification and rejection flow.
- Wispr Flow usage instructions.

Test Tamil, English, and Tanglish text entry, and both Tamil and English notification preferences.

Do not claim that Tanglish recognition is guaranteed; it depends on the dictation system's recognition quality.

When finished, tell me how to proceed to Phase 5.
```

## Phase 5 --- Integration, testing and demo polish

``` text
# PHASE 5 — Integration Testing and Hackathon Demo Polish

Now review the entire CivicVoice project as a senior QA engineer and Flutter full-stack developer.

Do not rebuild the app from scratch. Inspect existing files and fix actual issues.

## End-to-end test scenario

Use this exact demo journey:

### Citizen
1. Open CivicVoice.
2. Select Citizen.
3. Choose Tamil as the response language.
4. Enter this complaint using Wispr Flow or keyboard:

"Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu."

5. If the location is missing, enter:

"Chromepet Gandhi Street."

6. Review and confirm the complaint.
7. Submit it.
8. Verify the complaint reference number.
9. Open My Complaints and check the status.

### Government Official
10. Return to role selection and select Government Official.
11. Open the new complaint.
12. Review the original transcript and structured details.
13. Assign it to Ravi Kumar.
14. Change status to In Progress.
15. Add resolution remarks and mark it Resolved.

### Citizen verification
16. Return to Citizen.
17. Open the complaint.
18. Hear or read the Tamil resolution notification.
19. Select Yes, Resolved.
20. Confirm that the complaint becomes CITIZEN_VERIFIED.

Also test rejection:
- Create or reuse another demo complaint.
- Mark it Resolved.
- Citizen selects No, Still Not Resolved.
- Confirm that it is reopened as IN_PROGRESS.

## Technical checks

- Run Flutter analysis.
- Run Flutter tests.
- Run backend tests.
- Fix compilation errors.
- Fix API integration errors.
- Check navigation and state updates.
- Check that the original transcript is preserved.
- Check that status changes persist after app refresh.
- Check that error and loading states work.
- Check that the app does not depend on hardcoded fake statistics.

## UI polish

- Improve spacing and alignment.
- Ensure all buttons are functional.
- Ensure Tamil text renders correctly.
- Ensure the app works on a typical Android phone screen.
- Remove unused screens and broken placeholder actions.
- Add useful empty states.
- Make the complaint lifecycle easy to understand.

## Final deliverables

1. A working Android Flutter app.
2. A working FastAPI backend.
3. SQLite persistence.
4. README with exact setup and run instructions.
5. A short hackathon demo script.
6. A list of known limitations.

Prioritize a stable end-to-end demo over adding new features.

At the end, give me the exact commands to run the backend and Flutter app simultaneously.
```

------------------------------------------------------------------------

## 6. Connect your Android phone to the backend

The Android app must use an address that can reach your laptop.
`localhost` inside the phone does not refer to your laptop.

### Option A --- Physical Android phone on the same Wi-Fi

Find your laptop's local IP address.

**Windows:**

``` powershell
ipconfig
```

**macOS / Linux:**

``` bash
ifconfig
```

In your Flutter API configuration, use your actual laptop IPv4 address:

``` dart
static const String baseUrl = 'http://YOUR_LAPTOP_IP:8000/api';
```

For example, replace `YOUR_LAPTOP_IP` with the actual address shown by
your network settings.

### Option B --- Android emulator

Use:

``` dart
static const String baseUrl = 'http://10.0.2.2:8000/api';
```

Make sure the backend runs with `--host 0.0.0.0` and your firewall
allows port 8000.

------------------------------------------------------------------------

## 7. Run the application

Open two terminals.

### Terminal 1 --- Backend

``` bash
cd civicvoice/backend
```

Activate the virtual environment, then run:

``` bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Terminal 2 --- Flutter

``` bash
cd civicvoice/mobile

flutter pub get
flutter devices
flutter run
```

### Build an Android APK

``` bash
flutter build apk --debug
```

The APK should be generated at:

``` text
mobile/build/app/outputs/flutter-apk/app-debug.apk
```

------------------------------------------------------------------------

## 8. Half-day execution schedule

  -----------------------------------------------------------------------
  Time                    Phase                   Goal
  ----------------------- ----------------------- -----------------------
  0:00--0:30              Project setup           Flutter, backend,
                                                  dependencies, Claude
                                                  setup

  0:30--1:15              Phase 1                 FastAPI, SQLite and
                                                  complaint APIs

  1:15--2:15              Phase 2                 Citizen app and
                                                  complaint submission

  2:15--3:00              Phase 3                 Official dashboard and
                                                  status updates

  3:00--3:40              Phase 4                 Wispr Flow
                                                  instructions, languages
                                                  and TTS

  3:40--4:30              Phase 5                 Integration testing and
                                                  demo preparation
  -----------------------------------------------------------------------

If time runs short, prioritize the complete complaint lifecycle over
visual extras or advanced features.

------------------------------------------------------------------------

## 9. Hackathon demo sequence

### Citizen

1.  Open CivicVoice and choose Citizen.
2.  Select Tamil as the response language.
3.  Dictate the garbage complaint in Tanglish using Wispr Flow.
4.  Provide the missing location: Chromepet Gandhi Street.
5.  Confirm and submit.
6.  Show the generated complaint reference number.

### Government Official

7.  Switch to Government Official.
8.  Open the new complaint.
9.  Show the original transcript and structured English details.
10. Assign Ravi Kumar.
11. Change the status to In Progress.
12. Add resolution remarks and mark it Resolved.

### Citizen verification

13. Switch back to Citizen.
14. Show the Tamil resolution notification and play the spoken message.
15. Confirm that the issue is resolved.
16. Show the final CITIZEN_VERIFIED status.

Also demonstrate the rejection path if time permits: the citizen rejects
the resolution and the complaint returns to IN_PROGRESS.

------------------------------------------------------------------------

## 10. Final hackathon advice

Do not spend the half-day trying to make every feature perfect.

Your strongest demo is one complete, working journey:

**Citizen speaks → complaint is registered → official acts → issue is
resolved → citizen verifies.**

That end-to-end flow is more compelling than many disconnected features.

Before presenting, test Wispr Flow on the actual Android demo phone in
Tamil, English, and Tanglish. Keep keyboard input as a backup. Also
verify that Tamil text-to-speech works on the device; if not, show the
translated notification text clearly.

### Scope boundaries for the prototype

Leave these out unless the core flow is already stable:

-   GPS-based location detection
-   Real government authentication or integrations
-   Push notifications
-   Live tracking and WebSockets
-   Complex multi-department workflows
-   Advanced speech recognition or custom language models
-   Production-grade deployment and security infrastructure

Build a reliable prototype first. Document its limitations honestly.
