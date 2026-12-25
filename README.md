# YouMate Flutter app

A Flutter dating and date-planning app with discovery, places, ideas, gifts, inbox and profile features.

## Included screens

- Welcome, login, registration, OTP and profile setup UI
- Discover: profile cards, interests, pass/like actions, discovery filters and profile entry
- Places: nearby cafés/restaurants/outdoor/activity places, Places API text search, open-now filter, distance and rating metadata, list/map switch, place detail and Google Maps handoff
- Ideas: activity discovery and a date-plan composer with date/time selection
- Gifts: curated gifts, category filters, gift detail sheet and affiliate disclosure
- Inbox: matches, messages/date-plan tabs, chat screen, date-plan card, block/report actions
- Profile: edit/preview profile, discovery preferences and safety centre

The UI uses sample profile, message, activity and gift data until backend integrations are connected. Google Places is the live external data integration once configured.

## Tech stack

- Flutter / Dart
- flutter_bloc using Bloc, Event and State (no Cubit)
- dio for Google Places API (New) REST requests
- geolocator for foreground device location
- google_maps_flutter for the Android map surface and place markers
- url_launcher for opening Google Maps directions externally

Use Flutter 3.44 or newer (the selected package releases require a recent Flutter/Dart SDK).

## Google Cloud setup

Create a Google Cloud project, enable billing, and enable only these APIs:

1. **Places API (New)** – nearby and text search.
2. **Maps SDK for Android** – map tiles, markers and the user's map location.

Create two separate API keys:

- **Places REST key**: restrict this key to Places API (New). The app supplies it to the Places REST request using --dart-define.
- **Android Maps SDK key**: restrict this key to Maps SDK for Android and to the Android application identity. The current Android application ID is com.example.youmate; use the SHA-1 signing certificate fingerprint for your build.

Do not use a Maps SDK-restricted Android key for the Places REST request. Keep the two keys separate so each key can have the correct API restrictions.

### Android native Maps SDK key

The Android runner reads MAPS_API_KEY from android/local.properties (or from the MAPS_API_KEY environment variable in CI). Append the following line to your existing android/local.properties file, without removing the Flutter SDK properties already present:

~~~properties
MAPS_API_KEY=YOUR_ANDROID_MAPS_SDK_KEY
~~~

The root .gitignore already excludes android/local.properties. Never commit this file or the actual key. The Android manifest uses a Gradle manifest placeholder, so the key is not written into the committed manifest source.

### Run the app

After adding the native key, run:

~~~bash
flutter run \
  --dart-define=GOOGLE_PLACES_API_KEY=YOUR_PLACES_REST_KEY \
  --dart-define=GOOGLE_MAPS_SDK_CONFIGURED=true
~~~

The Places key is passed at compile time to Dart. The Maps SDK key is read separately by Gradle from android/local.properties. GOOGLE_MAPS_SDK_CONFIGURED=true only enables the in-app map UI; it does not supply the native key.

If you are running without the native map configured yet, omit GOOGLE_MAPS_SDK_CONFIGURED=true; nearby Places list searches can still work, and the map setup panel remains visible.

To run the UI without Places access, omit GOOGLE_PLACES_API_KEY. Places search will display a configuration/API error rather than making a successful Google request.

### Key security

A key passed through --dart-define is embedded in the mobile application and can be extracted from the built app. Restrict it to Places API (New), set quotas and billing alerts, and do not commit it to Git. For a public production release, proxy Places REST requests through your own backend and keep the server-side key there.

The Maps SDK key is also present in the installed app. Restrict it to Maps SDK for Android and the app's package name plus signing-certificate SHA-1. Use separate development and production keys where practical.

## Places API fields and cost control

The REST client uses:

- POST https://places.googleapis.com/v1/places:searchNearby
- POST https://places.googleapis.com/v1/places:searchText

It requests a defined field mask for place ID, display name, formatted address, coordinates, rating, user-rating count, regular opening hours, price level, primary type, website and Google Maps URL. The field mask is intentional: Google requires a field mask for Nearby Search (New), and requested fields affect billing. Photos and review text are not requested in this initial build.

## Directions and location sharing

YouMate does not call Routes API or calculate driving routes itself. The venue detail screen opens the selected place in Google Maps using an external directions URL. Future person-to-person live location sharing can use the in-app Maps SDK map and your own real-time location-sharing service; it does not require Routes API.

## Current integration boundary

Implemented:

- Foreground location permission and current position retrieval
- Nearby café/restaurant/park/activity search
- Text search biased around the current location
- Place list, category chips, open-now client filter and map markers
- Place details and external Google Maps directions handoff

Backend API work is being added on feature/youmate-dating-domain:

- Phone OTP authentication and reuse of the existing medusa.users identity
- Dating profiles, photos, interests, preferences and discovery
- Likes, mutual matches, unmatch, block, report and REST message history/send APIs
- Date-plan invitations, saved places, gift catalogue/click tracking and offers
- Admin moderation APIs for reports, gifts and offers

Still requires integration/release work:

- Flutter Bloc/repository wiring to replace sample data with the new APIs
- Socket.IO real-time messaging adapter; the existing socket_chat_app still uses medusa chat tables
- Business partner onboarding, payments/settlement and confirmed table-booking provider
- Profile media-upload handoff, dating push notifications and live-location sharing
- Build and integration tests against a staging database after applying database/dating_schema.sql

## Project structure

Each feature follows the same MVC-style folder layout, with Bloc/Event/State in the controller layer:

~~~text
lib/
  app/
  core/
    config/
    location/
    theme/
    widgets/
  features/
    auth/{controller,model,view}/
    discover/{controller,model,view}/
    gifts/{controller,model,view}/
    ideas/{controller,model,view}/
    inbox/{controller,model,view}/
    places/{controller,model,view}/
    profile/{controller,model,view}/
~~~

## References

- Google Places API (New): https://developers.google.com/maps/documentation/places/web-service
- Google Maps SDK for Android: https://developers.google.com/maps/documentation/android-sdk
- Google Maps for Flutter setup: https://developers.google.com/maps/flutter-package/config
- Flutter BLoC: https://pub.dev/packages/flutter_bloc
