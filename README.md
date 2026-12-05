# AI-Based Interview Platform

An intelligent, cross-platform technical interview application built with **Flutter**, **Firebase**, **Node.js**, **Socket.IO**, and **Python** for resume parsing and adaptive real-time voice interviews.

## Overview

This platform streamlines candidate screening by combining resume ingestion, real-time conversational voice interviews, and structured evaluation reporting inside a unified mobile and admin workflow.

## Key Features

- **Authentication & Role Management:** Candidate login/signup, profile completion, and admin review dashboard backed by Firebase Auth and Firestore.
- **Resume Parsing:** Python-based resume extraction (`backend/python/resume_parser.py`) integrated with the Node.js API server.
- **Real-Time Voice Interviews:** Bidirectional audio capture (`record`, `flutter_sound`, `speech_to_text`), neural/device text-to-speech (`flutter_tts`), and low-latency Socket.IO/WebSocket streaming.
- **Interview Setup & Reports:** Configurable interview sessions, dynamic question progression, and post-interview evaluation screens.
- **Offline Caching:** Local session caching with Hive and Path Provider.

## Tech Stack

- **Mobile Client:** Flutter, Dart, GetX, Dio, Socket.IO Client, Speech-to-Text, Flutter TTS, Hive
- **Backend & Services:** Node.js, Express.js, Socket.IO, OpenAI API, Fluent-FFmpeg, Python (Resume Parser)
- **Cloud & Storage:** Firebase Auth, Cloud Firestore, Firebase Storage, Firebase App Check

## Project Structure

```text
├── lib/
│   ├── bindings/        # GetX dependency injection bindings
│   ├── config/          # App constants and configuration
│   ├── controllers/     # Auth, Audio, Interview, Resume, Admin, Profile controllers
│   ├── models/          # User, Job, and Application models
│   ├── pages/           # Splash, Auth, Home, Resume, Interview, Report, Admin screens
│   ├── services/        # Socket.IO, Audio, and Firebase service layers
│   └── widgets/         # Reusable UI components
└── backend/
    ├── server.js        # Express + Socket.IO real-time server
    └── python/          # Resume parsing utility
```

## Setup & Installation

```bash
# 1. Install Flutter dependencies
flutter pub get

# 2. Configure Firebase (firebase_options.dart / google-services.json)
# 3. Start backend services
cd backend && npm install && node server.js

# 4. Run the Flutter application
flutter run
```

## Recommended Improvements

- Add `.env.example` documenting required backend environment variables (`OPENAI_API_KEY`, Firebase service credentials).
- Add automated unit and widget tests under `test/`.
- Include annotated screenshots or a short demo GIF of the interview flow.
