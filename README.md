# MedRAG Mobile App

MedRAG is a Flutter-based medical question-answering mobile application with Firebase-backed authentication/profile management and a placeholder integration point for an external RAG backend service.

## System Overview

The app is built as a modular, feature-first Flutter client that combines:

- Firebase Authentication for sign-in, sign-up, password reset, and session identity.
- Cloud Firestore (database `meddb`) for user profile persistence.
- Firebase Storage for profile image upload and retrieval.
- Hive local storage for lightweight offline-friendly caching (auth snapshot/history cache/settings).
- A repository + BLoC architecture to separate UI, domain logic, and data access.
- A query pipeline designed to call an external backend RAG API (currently scaffolded with explicit placeholder request/response contracts).

At runtime, the app initializes Firebase and Hive, wires repositories/data sources in a root app container, and drives each feature through dedicated BLoCs.

## Current Functional Scope

- Auth
	- Email/password login and registration
	- Password reset
	- Sign-out
- Profile
	- View and edit profile data
	- Edit first and second name (stored as full name)
	- Edit email and phone
	- Upload profile image to Firebase Storage
	- Persist profile data to Firestore
- Query
	- Query chat-style UI
	- Backend API placeholder and temporary local fallback response
- History
	- Query history retrieval/caching/deletion flow scaffolded

## Project Structure

Top-level code layout:

- `lib/app`: App bootstrap, router, theme
- `lib/core`: Constants, network clients/interceptors, shared error handling/utilities
- `lib/features/auth`: Authentication feature (data/domain/presentation)
- `lib/features/query`: Query/RAG interaction feature
- `lib/features/history`: Query history feature
- `lib/features/profile`: Profile feature (Firestore + Storage integration)
- `lib/shared`: Reusable UI widgets and common components

## Data and Integration Summary

- Firebase Auth: identity and auth session
- Firestore: profile document storage (`profiles/{uid}`)
- Firebase Storage: avatar image files (`users/{uid}/avatar_<timestamp>.<ext>`)
- Hive:
	- `user_box`: cached auth user snapshot
	- `history_box`: cached query history
	- `settings`: local app preferences
	- `profile_box`: currently opened but profile source of truth is Firestore

## Backend RAG Integration Status

The query data source includes a placeholder API contract for the backend RAG pipeline:

- Request builder: `_buildRagRequest(question)`
- Response parser: `_parseRagResponse(data, fallbackQuestion)`
- Temporary fallback while backend is unavailable

To connect your backend, update:

- `lib/core/constants/api_constants.dart` base URL and endpoints
- `lib/features/query/data/datasources/query_remote_datasource.dart` request/response mapping

## Run Locally

1. Install Flutter SDK and platform toolchains.
2. Configure Firebase for Android/iOS (already scaffolded in `firebase_options.dart`).
3. Ensure Firestore and Storage are enabled in Firebase Console.
4. Install dependencies:

```bash
flutter pub get
```

5. Run the app:

```bash
flutter run
```

## Strict Setup Instructions (Clean Machine)

Use this sequence exactly for repeatable setup on a new machine.

1. Install required tools

- Flutter 3.22+ and Dart SDK bundled with Flutter
- Android Studio + Android SDK + emulator
- Xcode (for iOS builds on macOS only)
- Node.js LTS (for Firebase CLI)

2. Verify toolchain

```bash
flutter --version
flutter doctor
```

3. Clone and enter project

```bash
git clone <your-repo-url>
cd medrag
```

4. Install dependencies

```bash
flutter pub get
```

5. Configure Firebase (required for current auth/profile implementation)

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

6. Enable Firebase services in Console

- Authentication (Email/Password)
- Cloud Firestore (database ID must match app config, currently `meddb`)
- Firebase Storage

7. Apply development rules (minimum)

Firestore rules:

```txt
rules_version = '2';
service cloud.firestore {
	match /databases/{database}/documents {
		match /profiles/{userId} {
			allow read, write: if request.auth != null && request.auth.uid == userId;
		}
	}
}
```

Storage rules:

```txt
rules_version = '2';
service firebase.storage {
	match /b/{bucket}/o {
		match /users/{userId}/{allPaths=**} {
			allow read, write: if request.auth != null && request.auth.uid == userId;
		}
	}
}
```

8. Run app

```bash
flutter run
```

9. Smoke test

- Register/login
- Open profile and edit first/second name, email, phone
- Upload avatar
- Submit a query

## Environment and Configuration

- API constants live in `lib/core/constants/api_constants.dart`.
- Firebase options are generated in `lib/firebase_options.dart`.
- If using a non-default Firestore database ID, keep it aligned with the profile data source configuration.

## Python Backend Integration (Direct Guide)

You can use your own Python backend for the RAG pipeline without changing UI code.

### What is already prepared

- Query requests are routed through `QueryRemoteDataSourceImpl`.
- Placeholder methods already exist:
	- `_buildRagRequest(question)`
	- `_parseRagResponse(data, fallbackQuestion)`

### Required backend contract

Endpoint:

- `POST /query/submit`

Request JSON example:

```json
{
	"question": "What are symptoms of endocarditis?",
	"sessionId": "mobile-app-session",
	"topK": 5,
	"includeSources": true
}
```

Response JSON example:

```json
{
	"id": "a0f9c9f1-1234-4c5d-b7f8-76543210abcd",
	"question": "What are symptoms of endocarditis?",
	"answer": "Common symptoms include fever, fatigue...",
	"sources": [
		{
			"title": "AHA Infective Endocarditis Guideline",
			"url": "https://example.org/guideline",
			"page": "12",
			"confidence": 0.92
		}
	],
	"createdAt": "2026-05-12T12:00:00.000Z"
}
```

### Flutter changes for Python backend

1. Set your backend base URL in `lib/core/constants/api_constants.dart`
2. Adjust request payload in `_buildRagRequest`
3. Adjust parser in `_parseRagResponse`
4. Remove temporary fallback logic when backend is stable

### If you want Python backend instead of Firebase

Current app uses Firebase for auth/profile/media. To fully replace Firebase with Python services:

1. Auth
- Replace FirebaseAuth calls in `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- Return `UserModel` from your auth endpoints (`/auth/login`, `/auth/register`, etc.)

2. Profile
- Replace Firestore/Storage logic in `lib/features/profile/data/datasources/profile_remote_datasource.dart`
- Use backend endpoints like:
	- `GET /user/profile`
	- `PUT /user/profile`
	- `POST /user/profile/avatar`

3. Keep existing BLoCs and UI
- Presentation and repository boundaries are already in place; most changes stay in data sources.

### Minimal FastAPI skeleton (example)

```python
from fastapi import FastAPI
from pydantic import BaseModel
from datetime import datetime
import uuid

app = FastAPI()

class QueryRequest(BaseModel):
		question: str
		sessionId: str | None = None
		topK: int = 5
		includeSources: bool = True

@app.post("/api/v1/query/submit")
def submit_query(req: QueryRequest):
		return {
				"id": str(uuid.uuid4()),
				"question": req.question,
				"answer": "Placeholder answer from Python backend",
				"sources": [],
				"createdAt": datetime.utcnow().isoformat() + "Z"
		}
```

## Architecture Reference

For a deep technical architecture breakdown, see:

- `SYSTEM_ARCHITECTURE.md`

## Backend Contract Specification

The concrete API contract for full Python-backend replacement is defined in:

- `BACKEND_CONTRACT_SPEC.yaml`

Use this file as the implementation and integration source of truth for:

- Auth endpoints and token lifecycle
- Profile and avatar APIs
- Query submission/history APIs
- Standardized error codes and error payloads
