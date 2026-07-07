# Tiny CRM

Offline customer manager for small sellers. Built with Flutter for Android & iOS.

## Features

- **Customer management** — name, notes, last contact, next call date
- **Fully offline** — all data stored on device via SharedPreferences
- **Follow-up dashboard** — overdue, today, and upcoming calls
- **Star economy** — earn stars by daily login, adding customers, completing follow-ups
- **Shop** — spend stars on themes, backgrounds, card skins, and premium features
- **Google Play Billing** — 10 consumable star packs + remove ads (non-consumable)
- **Remote config** — `https://api2.blwsmartware.net/R225.json` (`disable=1` hides billing UI)

## Package

- **applicationId:** `com.tinycrmmng.tinycrm`
- **IAP prefix:** `tcm_pack_1` … `tcm_pack_10`, `tcm_remove_ads`

## Setup

```bash
flutter pub get
python tool/generate_logo.py
dart run flutter_launcher_icons
flutter build appbundle --release
```

## Google Play

1. Create app with package `com.tinycrmmng.tinycrm`
3. Upload 512×512 icon (`assets/logo.png`)
4. Configure signing via `key.properties`

## IAP Remote Config

When `disable=1` in R225.json:
- Google Billing purchase popup is hidden
- Shop menu remains visible — users buy features with earned stars
