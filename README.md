# 🛡️ Trinetra — Silent SOS & Women's Safety App

A Flutter application that provides a discreet, instant safety SOS system for women.
Trigger an emergency alert without taking your phone out of your pocket.

---

## Features

- **Silent SOS Trigger** — Volume button pattern or on-screen SOS button
- **Live GPS via SMS** — Sends your real-time location to 3 emergency contacts
- **Automatic Location Updates** — Resends location every 2 minutes until cancelled
- **Fake Incoming Call Screen** — Provides visual cover while alert is dispatched
- **Incident Log** — Timestamped history of all SOS events with location
- **"I'm Safe" Cancel** — Notifies all contacts you are safe with one tap
- **Dark UI** — Minimal, fast, stress-free interface

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x / Dart |
| State Management | Provider |
| Local Database | SQLite (sqflite) |
| Preferences | shared_preferences |
| Location | geolocator |
| SMS | telephony |
| Permissions | permission_handler |

---

## Setup Instructions

### Prerequisites
- Flutter SDK installed (3.0+)
- Android Studio or VS Code with Flutter extension
- Android device or emulator (Android 8.0+)
- Physical device recommended for SMS testing

### Steps

```bash
# 1. Clone or extract project
cd Trinetra

# 2. Install dependencies
flutter pub get

# 3. Run on connected device
flutter run
```

### First Run Setup
1. Open the app → tap Settings (gear icon)
2. Enter your name
3. Set fake caller name (e.g. "Dad", "Mom")
4. Add up to 3 emergency contacts with phone numbers
5. Tap home screen shield to activate protection

---

## How SOS Works

1. Shield must be **Active** (green) on home screen
2. Tap the red **SOS** button → confirm
3. App immediately:
   - Gets your GPS coordinates
   - Sends SMS with Google Maps link to all contacts
   - Saves incident to log
   - Sends location update every 2 minutes
4. When safe → tap **"I am safe"** → contacts are notified

## Fake Call Feature

- Tap **Fake Call** button on home screen
- Phone shows a realistic incoming call screen from your preset caller name
- Provides visual cover that someone knows where you are
- The attacker sees a normal phone call

---

## Project Structure

```
lib/
├── main.dart                  # App entry point
├── theme/app_theme.dart       # Dark theme config
├── models/
│   ├── contact.dart           # Emergency contact model
│   └── incident.dart          # SOS incident model
├── services/
│   ├── storage_service.dart   # SQLite operations
│   ├── location_service.dart  # GPS operations
│   └── sms_service.dart       # SMS dispatch
├── providers/
│   └── shield_provider.dart   # Core state management
├── screens/
│   ├── home_screen.dart       # Main shield screen
│   ├── fake_call_screen.dart  # Fake call UI
│   ├── setup_screen.dart      # Contacts & settings
│   └── incident_log_screen.dart # SOS history
└── widgets/
    └── shield_button.dart     # Animated shield button
```

---

## Permissions Required (Android)

- `SEND_SMS` — Send emergency alerts
- `ACCESS_FINE_LOCATION` — Get precise GPS coordinates
- `ACCESS_BACKGROUND_LOCATION` — Update location while screen is off
- `FOREGROUND_SERVICE` — Keep shield active in background
- `VIBRATE` — Haptic feedback on trigger

---

## Built By

**Vaibhavi Sharma** — B.Tech CSE, SRM IST  
Flutter Developer · UI/UX Designer  
vaibhavibhashyam@gmail.com
