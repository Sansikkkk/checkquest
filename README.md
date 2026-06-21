# CheckQuest 🧾⚡

> Scan receipts · Earn XP · Level up your nutrition game

## Tech Stack
- **Flutter** 3.x (iOS + Android)
- **Riverpod** — state management
- **GoRouter** — navigation
- **FL Chart** — charts & graphs
- **Google Fonts** — Bebas Neue, DM Sans, Space Mono
- **Flutter Animate** — animations
- **Camera / Image Picker** — receipt scanning
- **Google ML Kit** — OCR text recognition

---

## Quick Start

### 1. Prerequisites
```bash
flutter --version   # needs 3.0+
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run on device
```bash
# Android
flutter run

# iOS (needs Mac + Xcode)
flutter run -d ios

# Check all connected devices
flutter devices
```

---

## Project Structure

```
lib/
├── main.dart               # Entry point + routing
├── theme/
│   └── app_theme.dart      # Colors, typography, shadows
├── models/
│   └── models.dart         # Product, Receipt, User, Rank models
├── data/
│   └── mock_data.dart      # Development mock data
├── screens/
│   ├── splash_screen.dart  # Animated splash
│   ├── auth_screen.dart    # Login / Register
│   ├── main_shell.dart     # Bottom navigation wrapper
│   ├── home_screen.dart    # Dashboard + recent receipts
│   ├── scan_screen.dart    # Camera viewfinder + upload
│   ├── receipt_detail.dart # Full receipt breakdown
│   ├── profile_screen.dart # User profile + ranks + shop
│   └── stats_screen.dart   # Charts + global leaderboards
└── widgets/
    └── widgets.dart        # Reusable components
```

---

## Android Setup

In `android/app/src/main/AndroidManifest.xml`, add permissions:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

Minimum SDK: **21** (Android 5.0)

In `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

---

## iOS Setup

In `ios/Runner/Info.plist`, add:
```xml
<key>NSCameraUsageDescription</key>
<string>CheckQuest needs camera access to scan your receipts</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>CheckQuest needs photo access to upload receipt images</string>
```

Minimum iOS: **13.0**

---

## App Design System

### Colors
| Name     | Hex       | Usage              |
|----------|-----------|-------------------|
| accent   | #FF4400   | Primary CTAs, XP  |
| accent2  | #FF7A00   | Secondary, badges |
| green    | #00B341   | Common tier, XP+  |
| blue     | #0066FF   | Rare tier         |
| red      | #E8001E   | Trash tier, XP−   |
| yellow   | #F5C518   | Currency (крышки) |
| dark     | #1A1714   | Headers, HUD      |
| offWhite | #F7F6F2   | Main background   |

### Tiers
- 🟢 **COMMON** — bread, water, fruit, vegetables
- 🔵 **RARE** — high protein/fat/carb items (eggs, cheese, meat)
- 🔴 **TRASH** — junk food (chips, soda, sweets)

### Ranks (1–10)
1. 🍟 Chip Rookie
2. 🍪 Cookie Cadet
3. 🍝 Pasta Private
4. 🥚 Egg Agent
5. 🥛 Yogurt Veteran
6. 🍗 Chicken Commander
7. ⚡ Carb Crusher
8. 🐟 Omega Operative
9. 🥦 Veggie Warlord
10. 👑 Nutrition God

---

## Next Steps (Backend)
- [ ] Firebase Auth — user registration/login
- [ ] Firestore — receipts, products, user data
- [ ] Cloud Vision API — OCR for receipt scanning
- [ ] Cloud Functions — XP calculation, rank updates
- [ ] Global leaderboard aggregation
