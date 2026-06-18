# AttendX 🎯

**Project Date:** June 18, 2026  
**Enterprise-Grade Attendance Tracking System**

---

## ❓ The Problem

Organizations struggle with **manual attendance tracking** — paper logs, spreadsheets, or fragmented tools that lack real-time visibility, introduce human error, and waste administrative hours. No centralized way to **record, monitor, and manage attendee presence** across departments.

---

## ✅ The Solution

AttendX is a **production-ready mobile application** that solves attendance tracking with:

- **Real-time sync** — Every check-in, check-out, and status update reflects instantly across all devices via Firebase Cloud Firestore 📡
- **One-tap operations** — Mark attendance, add/edit/delete attendees with minimal friction ⚡
- **Enterprise-grade validation** — Regex email/phone checks, non-empty enforcement, typed data models 🛡️
- **Professional UI/UX** — Material 3 design with light/dark mode, loading states, error handling, and confirmation dialogs 🎨

---

## 🏗️ Architecture

```
lib/
├── core/                              # Shared infrastructure
│   ├── di/                            # Dependency Injection via get_it 💉
│   │   └── injection_container.dart
│   ├── routing/                       # Named route generator 🧭
│   │   └── app_router.dart
│   ├── theme/                         # Material 3 light/dark themes 🌗
│   │   └── app_theme.dart
│   ├── helpers/                       # Validators (email regex, phone, etc.) ✅
│   │   └── validators.dart
│   └── widgets/                       # Reusable components
│       ├── app_loading_widget.dart    #   Loading spinner
│       ├── app_error_widget.dart      #   Error + retry
│       ├── confirm_dialog.dart        #   Confirmation dialogs
│       ├── empty_state_widget.dart    #   Empty state placeholder
│       └── status_badge.dart          #   Attendance status badge
│
└── features/                          # Feature modules 📦
    └── home/                          # Attendance feature
        ├── data/                      # 📀 Data layer
        │   ├── models/
        │   │   └── attendee_model.dart    # Entity with fromFirestore/toFirestore
        │   └── repositories/
        │       ├── attendee_repository.dart          # Abstract interface
        │       └── firebase_attendee_repository.dart # Firestore CRUD + stream
        ├── logic/                     # 🧠 Business logic (Cubit)
        │   ├── attendee_cubit.dart
        │   └── attendee_state.dart
        └── ui/                        # 🖥️ Presentation layer
            ├── screens/
            │   ├── home_screen.dart               # Real-time attendee list
            │   └── add_edit_attendee_screen.dart   # Add/Edit validated form
            └── widgets/
                └── attendee_list_tile.dart         # Attendee card with actions
```

### Design Principles 📐

| Principle | Implementation |
|-----------|---------------|
| **Separation of Concerns** | `data/` → `logic/` → `ui/` layers are strictly isolated per feature |
| **Unidirectional Data Flow** | UI → Cubit → Repository → Firestore (and back via streams) 🔄 |
| **Dependency Injection** | All services registered centrally via `get_it` |
| **Reactive Updates** | Firestore `snapshots()` stream pushes real-time changes |
| **State Management** | Cubit with 4 clear states: `initial` → `loading` → `loaded` / `error` |

---

## 🚀 Features

| Feature | What it does |
|---------|-------------|
| **Add Attendee** ➕ | Form with first/last name, email (regex), phone, department |
| **Real-time List** 📋 | Live attendee list auto-syncs from Firestore |
| **Check In/Out** 🔵🟠 | One-tap attendance with timestamps |
| **Status Badges** 🏷️ | Present 🟢, Absent 🔴, Late 🟠, Excused 🔵 |
| **Edit Attendee** ✏️ | Tap any card to update details |
| **Delete Attendee** 🗑️ | Confirmation dialog before removal |
| **Dark Mode** 🌙 | System-aware Material 3 light/dark theming |
| **Error Handling** 🛡️ | SnackBars, loading spinners, retry button, empty states |

---

## 🧩 Data Model

```
AttendeeModel
├── id: String              ← Firestore document ID
├── firstName: String
├── lastName: String
├── email: String           ← Validated via regex
├── phone: String           ← Validated via regex
├── department: String
├── status: AttendanceStatus ← present | absent | late | excused
├── checkInTime: DateTime?  ← Auto-recorded on check-in
├── checkOutTime: DateTime? ← Auto-recorded on check-out
├── createdAt: DateTime
└── updatedAt: DateTime
```

Serialized to/from Firestore using `fromFirestore()` / `toFirestore()` with `Timestamp` ↔ `DateTime` conversion.

---

## ⚙️ State Flow (Cubit)

```
User Action → Cubit Method → Repository → Firestore → Stream → UI Update
                                                         ↓
                                                    Real-time sync
```

**AttendeeCubit** methods:
- `fetchAttendees()` — Subscribe to Firestore stream
- `addAttendee()` ➕ — Add document, stream auto-refreshes
- `updateAttendee()` ✏️ — Update document, stream auto-refreshes
- `deleteAttendee()` 🗑️ — Delete document, stream auto-refreshes
- `checkIn()` 🔵 — Set status=present + timestamp
- `checkOut()` 🟠 — Add check-out timestamp

**AttendeeState** transitions:
```
initial → loading → loaded(attendees) → (real-time updates)
                  → error(message) → (retry) → loading
```

---

## 🛠️ Setup

### Prerequisites
- Flutter SDK ^3.12.0
- Firebase CLI
- Firebase project with Cloud Firestore enabled

### Quick Start

```bash
git clone <repo-url>
cd attendx
flutter pub get
flutter run
```

To reconfigure Firebase for your own project:
```bash
flutterfire configure
```

### Firestore Security Rules 🔒

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /attendees/{document} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_bloc` | ^9.1.0 | State management (Cubit) |
| `cloud_firestore` | ^6.6.0 | Real-time Firestore database |
| `firebase_core` | ^4.11.0 | Firebase initialization |
| `get_it` | ^8.0.3 | Dependency injection |
| `equatable` | ^2.0.7 | Value equality for state classes |
| `intl` | ^0.20.2 | Date/time formatting |

---

## 🏆 Why AttendX?

| Advantage | Detail |
|-----------|--------|
| 🧱 **Clean Architecture** | Strict `core` / `feature` separation — easy to extend |
| 📡 **Real-time Sync** | Firestore streams eliminate manual refresh |
| 🎨 **Material 3 Design** | Modern, responsive, light/dark mode |
| 🔒 **Input Validation** | Regex email/phone, non-empty enforcement |
| 🛡️ **Error Resilience** | Comprehensive SnackBars, retry, loading states |
| 🧪 **Testable** | DI + Cubit pattern makes unit testing straightforward |
| 📱 **Cross-platform** | Runs on Android, iOS, Web, macOS, Windows, Linux |

---

## 📄 License

All rights reserved. Proprietary enterprise application.
# AttendX
