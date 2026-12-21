# Emergency WA: Redesign

A cross-platform mobile app built with Flutter, based on my high-fidelity Figma prototype from Assessment 3. It gives residents and visitors a quick, clear way to see bushfire warnings, fire danger ratings and watch zones in Western Australia.

This project was created for **ICT725 User Experience and Mobile Application Development, Assessment 4** at King's Own Institute.

> **Note:** The app uses sample data only. It is not connected to live emergency feeds and must not be used in a real emergency. In an emergency, call 000.

## Design

Figma prototype: https://www.figma.com/proto/5izwj5UyCgVYcgelPAehwA/Emergency-WA--Redesign?node-id=136-4097&t=RcvozBYzu5R36auQ-1

## Features

- **Home:** warnings map with markers, warning cards, search bar with "Near me", and Warnings / Fire danger / Fire bans tabs
- **Warning detail:** affected area, source, last update, "What to do" and "Read aloud"
- **Fire danger and Fire bans:** Today / Tomorrow toggle, ratings shown as number, name and colour, and a "What does this mean?" explanation
- **Search:** place search start, WA search results, location details, and a no-results state; locations can be saved as watch zones or opened in the main map view
- **Watch zones:** add and save named places, set a watch radius and alert preference, then view or manage zones with a "Watch zone saved" confirmation
- **Call 000:** a fixed button on main screens with a confirmation step before calling
- **Navigation:** bottom navigation bar (Map, Warnings, Inbox, My hub)

### Not implemented

- Live warning data and real push notifications (these need a backend)
- Live map data and navigation (an illustrated local Perth map with sample markers is used)
- Alerts inbox, Resources section and Radio

## Tech

- Flutter and Dart
- State management: [provider](https://pub.dev/packages/provider)
- Sample data stored in Dart files (no backend)

## Project structure

```
lib/
  main.dart          App entry point
  theme.dart         Colours and theme from the Figma design
  models/            Data classes (Warning, WatchZone, ...)
  data/              Sample data
  providers/         App state (Provider)
  screens/           App screens
  widgets/           Reusable widgets (Call 000 button, warning card, ...)
```

## How to run

1. Install [Flutter](https://docs.flutter.dev/get-started/install) and an Android emulator (or connect an Android phone with USB debugging on).
2. Clone the repository:
   ```
   git clone https://github.com/Subham0623/Emergency_wa.git
   cd emergency_wa
   ```
3. Get the packages:
   ```
   flutter pub get
   ```
4. Run the app:
   ```
   flutter run
   ```

## Author

Subham Kafle, 20038928, ICT725, King's Own Institute