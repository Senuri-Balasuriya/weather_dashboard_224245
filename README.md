# Weather Dashboard 224245

**Final Individual Assignment: Personalized Weather Dashboard (Flutter + REST)**

## Project Overview
A Flutter application that derives coordinates from a student index number and displays real-time weather information using the Open-Meteo API.

## Features Implemented

### ✅ Index to Coordinates Conversion
- Reads student index (e.g., 224245H)
- Derives latitude/longitude using the formula:
  - `lat = 5 + (firstTwo / 10.0)` → Range: 5.0 to 15.9
  - `lon = 79 + (nextTwo / 10.0)` → Range: 79.0 to 89.9
- Example: Index 224245H → Lat: 7.20, Lon: 83.20

### ✅ Weather API Integration
- Uses Open-Meteo API (no API key required)
- Endpoint: `https://api.open-meteo.com/v1/forecast?latitude=LAT&longitude=LON&current_weather=true`
- Displays:
  - Temperature (°C)
  - Wind speed (km/h)
  - Weather code (raw number)
  - Last update time

### ✅ UI Components
- Text input for student index (pre-filled with 224245H)
- Computed lat/lon display (2 decimal places)
- "Fetch Weather" button
- Loading indicator during API calls
- Request URL display (in tiny text for verification)
- Friendly error messages
- "(cached)" tag when showing offline data

### ✅ Offline Caching
- Uses `shared_preferences` to cache last successful result
- Shows cached data when offline with clear indicator
- Handles network errors gracefully

## How to Run

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Android Studio with Android emulator OR physical Android device
- VS Code with Flutter extension (optional)

### Setup Instructions

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run on Android:**
   ```bash
   flutter run -d <device-id>
   ```
   Or use the task: "Flutter Run - Android"

3. **Build APK:**
   ```bash
   flutter build apk --release
   ```

## Usage Instructions

1. **Enter Index**: The app is pre-filled with "224245H" (your student index)
2. **View Coordinates**: Latitude and longitude are computed automatically
3. **Fetch Weather**: Tap the "Fetch Weather" button to get current weather
4. **View Results**: See temperature, wind speed, weather code, and last update time
5. **Request URL**: The exact API request URL is shown at the bottom for verification
6. **Offline Mode**: Turn on airplane mode and tap fetch to see cached data with "(cached)" tag

## Testing Offline Mode

1. Run the app and fetch weather once (to cache data)
2. Enable airplane mode on your device
3. Tap "Fetch Weather" again
4. App will show the cached data with an orange "(cached)" tag
5. If no cache exists, a friendly error message is displayed

## Assignment Requirements Checklist

- ✅ Text input for index (pre-filled)
- ✅ Show computed lat/lon (2 decimals)
- ✅ "Fetch Weather" button with API call
- ✅ Display temperature, wind speed, weather code
- ✅ Show last updated time
- ✅ Display exact request URL (tiny text)
- ✅ Loading indicator while fetching
- ✅ Friendly error messages
- ✅ Cache with shared_preferences
- ✅ Show "(cached)" tag when offline

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── weather_model.dart       # Weather data model
├── screens/
│   └── home_screen.dart         # Main UI screen
├── services/
│   └── weather_service.dart     # API calls & caching
└── utils/
    └── index_converter.dart     # Index to coordinates conversion
```

## Dependencies

- `http: ^1.2.0` - For REST API calls
- `shared_preferences: ^2.2.2` - For local caching

## Student Information

- **Student Index**: 224245H
- **Computed Coordinates**:
  - Latitude: 7.20°
  - Longitude: 83.20°

## API Information

- **Provider**: Open-Meteo
- **Endpoint**: `https://api.open-meteo.com/v1/forecast`
- **Parameters**: latitude, longitude, current_weather=true
- **No API key required**

## Video Demo Requirements

The video demonstration should show:
1. App opening with pre-filled index
2. Computed coordinates displayed
3. Tapping "Fetch Weather" button
4. Live weather results appearing with request URL
5. Enabling airplane mode
6. Tapping "Fetch Weather" again
7. Cached data appearing with "(cached)" tag OR error if no cache

## Report Contents

Your report should include:
1. Student index and formula explanation
2. Screenshot(s) showing the request URL
3. 3-5 sentence reflection on what you learned and issues faced

## Notes

- The app handles network errors gracefully
- Cached data is stored locally using SharedPreferences
- The request URL is always visible for verification purposes
- Weather codes follow Open-Meteo standard (0=clear, 1-3=partly cloudy, etc.)

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
