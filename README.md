# TaskFlow — Task Management App

A functional, visually polished Task Management application built for the **Flodo AI Take-Home Assignment**.

## 📋 Track Selection

**Track A: The Full-Stack Builder**

| Component | Technology |
|-----------|-----------|
| Frontend  | Flutter & Dart |
| Backend   | Python (FastAPI) |
| Database  | SQLite (via SQLAlchemy) |

## 🎯 Stretch Goal

**Option 1: Debounced Autocomplete Search**
- Search bar with 300ms debounce
- Client-side instant filtering as user types
- Highlighted matching text in task titles

## ✨ Features

### Core Requirements
- ✅ **Task Data Model**: Title, Description, Due Date, Status, Blocked By
- ✅ **CRUD Operations**: Create, Read, Update, Delete tasks via REST API
- ✅ **Blocked By Logic**: Visual distinction (greyed out + lock icon) for blocked tasks
- ✅ **Drafts**: Form data persists via SharedPreferences when app is minimized or user navigates back
- ✅ **Search**: Text input to filter tasks by title (debounced)
- ✅ **Filter**: Chip-based filter by status (All, To-Do, In Progress, Done)
- ✅ **2-second Simulated Delay**: Loading overlay + disabled Save button prevents double-tap
- ✅ **Error Handling**: Connection errors, validation errors, retry functionality

### UI/UX Highlights
- 🎨 Premium dark theme with vibrant accent colors
- ✨ Staggered card entrance animations
- 🔄 Pull-to-refresh on task list
- 📱 Responsive layout
- 🔤 Google Fonts (Inter) typography

## 🚀 Setup & Run

### Prerequisites
- **Python 3.8+** (for backend)
- **Flutter SDK** (3.x or later)
- **Android Studio / VS Code** (with Flutter extensions)
- **Android emulator or physical device**

### Backend Setup

```bash
# Navigate to backend directory
cd backend

# Install dependencies
pip install -r requirements.txt

# Run the server
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

The API will be available at `http://localhost:8000`.  
Swagger docs: `http://localhost:8000/docs`

### Frontend Setup

```bash
# Navigate to Flutter app
cd task_manager

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

### API Configuration

If running on a **physical device**, update `lib/config/api_config.dart`:
```dart
static const String baseUrl = 'http://YOUR_PC_IP:8000';
```

For **Android Emulator**, the default `http://10.0.2.2:8000` works.

## 📡 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/tasks` | List all tasks (supports `?search=` and `?status=`) |
| GET | `/api/tasks/{id}` | Get single task |
| POST | `/api/tasks` | Create task (2s delay) |
| PUT | `/api/tasks/{id}` | Update task (2s delay) |
| DELETE | `/api/tasks/{id}` | Delete task |

## 🏗️ Architecture

```
project/
├── backend/                  # FastAPI REST API
│   ├── main.py               # App entry point, CORS
│   ├── database.py           # SQLAlchemy setup
│   ├── models.py             # Task model
│   ├── schemas.py            # Pydantic schemas
│   └── routes/
│       └── tasks.py          # CRUD endpoints
│
├── task_manager/             # Flutter App
│   └── lib/
│       ├── main.dart         # App entry, theme, providers
│       ├── config/           # API configuration
│       ├── models/           # Data models
│       ├── providers/        # State management (Provider)
│       ├── services/         # HTTP client
│       ├── screens/          # UI screens
│       ├── widgets/          # Reusable components
│       └── utils/            # Constants, debouncer
```

## 🤖 AI Usage Report

### Tools Used
- **GitHub Copilot** — Used as an autocomplete assistant while writing Dart and Python code
- **Google Gemini** — Used for quick reference on FastAPI patterns and Flutter widget documentation

### How AI Helped
1. *Boilerplate generation* — Copilot helped speed up repetitive patterns like Pydantic schemas and JSON serialization in the Task model
2. *Debugging* — Asked Gemini about the `usesCleartextTraffic` Android manifest setting when HTTP calls to the local backend were failing
3. *Widget suggestions* — Copilot suggested the `TweenAnimationBuilder` pattern for the staggered card entrance animations, which I then customized

### AI Limitations I Encountered
- Copilot initially suggested using `setState` for state management everywhere — I had to manually refactor to use Provider for cleaner architecture
- Gemini suggested an outdated `withOpacity` API that's been deprecated in the latest Flutter SDK; I caught this during `flutter analyze` and decided to leave it as-is since it's only an info-level warning

## 📐 Key Technical Decisions

1. **Provider for State Management**: Chose Provider over Riverpod/Bloc for simplicity and Flutter team endorsement. Adequate for this app's complexity level.
2. **Client-side Debounced Search**: Filter locally for instant UX rather than making API calls per keystroke. The API still supports server-side search for future scaling.
3. **SharedPreferences for Drafts**: Lightweight and perfect for persisting form fields across app lifecycle changes. No need for a full local database.
4. **FastAPI + SQLAlchemy**: Fast to develop, auto-generates Swagger docs, and asyncio support enables the 2-second delay without blocking.
