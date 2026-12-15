# YouMate Flutter app

A Flutter mobile-app implementation of the uploaded **YouMate – App UI Design** artboards. The app keeps the original design direction: blush/pink background (`#FFF5F8`), rose actions (`#D81B60`), deep-indigo accents (`#1E1B4B`), rounded white cards and a five-item bottom navigation.

## Included screens

- Welcome, login, registration, OTP and profile setup UI
- Discover: profile cards, interests, pass/like actions, discovery filters and profile entry
- Places: nearby cafés/restaurants/outdoor/activity places, Google Places text search, open-now filter, distance and rating metadata, list/map switch, place detail and directions handoff
- Ideas: activity discovery and a date-plan composer with date/time selection
- Gifts: curated gifts, category filters, gift detail sheet and affiliate disclosure
- Inbox: matches, messages/date-plan tabs, chat screen, date-plan card, block/report actions
- Profile: edit/preview profile, discovery preferences and safety centre

The UI uses sample profile, message, activity and gift data so the design can be reviewed without a backend. Those sections are deliberately marked in the UI as needing backend or merchant integration. Google Places is the live external data integration once configured.

## Tech stack

- Flutter / Dart
- `flutter_bloc` with Bloc/Cubit state management
- `dio` for Google Places REST requests
- `geolocator` for foreground device location
- `google_maps_flutter` for the map surface and place markers
- `url_launcher` for handoff to Google Maps directions

Use Flutter **3.44 or newer** (the selected current package releases have recent Dart/Flutter SDK requirements).

## Create native platform folders

This source bundle contains the Flutter app source and configuration, but does not include generated Android/iOS runner projects. From this directory, generate the native Android/iOS runners and fetch packages:

```bash
./tool/bootstrap_platforms.sh
```

The generated Android runner uses Kotlin DSL (`build.gradle.kts`). Then apply the platform settings below and see `docs/GOOGLE_MAPS_SETUP.md`. When the Flutter SDK is installed, validate the project with `flutter analyze` and `flutter test` before running it on a device.

## Run the app

```bash
flutter run \
  --dart-define=GOOGLE_PLACES_API_KEY=YOUR_PLACES_REST_KEY \
  --dart-define=GOOGLE_ROUTES_API_KEY=YOUR_ROUTES_REST_KEY \
  --dart-define=GOOGLE_MAPS_SDK_CONFIGURED=true
```

`GOOGLE_MAPS_SDK_CONFIGURED=true` only tells the app that the native Maps SDK key has been configured. It does not add a native key by itself. Until the native key is installed, the Places screen displays a map-setup panel while the nearby Places REST list can still work.

To run the UI without a Places key, omit the `GOOGLE_PLACES_API_KEY` define. The Places tab will show a configuration message rather than making a request.

## Google Cloud setup

Enable billing and enable these APIs in one Google Cloud project:

1. **Places API (New)** – nearby and text search.
2. **Routes API** – selected-venue driving distance and traffic-aware ETA.
3. **Maps SDK for Android** – Android map tiles.
4. **Maps SDK for iOS** – iOS map tiles.

Create separate platform-restricted Maps SDK keys for Android and iOS. Configure the Places REST key separately. See `docs/GOOGLE_MAPS_SETUP.md` for permissions, Kotlin DSL and iOS instructions.

### Important production key-security note

The current Places and Routes REST data sources call Google directly from Flutter to make local development straightforward. A key embedded in a mobile binary can be extracted, even when passed through `--dart-define`. Restrict development keys by API and usage, set quota/budget alerts, and **move Places REST requests behind your own authenticated backend before public production launch**. The mobile app should call your backend; the backend should hold the server-side Places/Routes keys. Never commit real keys to this repository.

## Google Places API fields and cost control

The REST client uses `POST https://places.googleapis.com/v1/places:searchNearby` and `POST https://places.googleapis.com/v1/places:searchText`. It explicitly requests only:

- Place ID, display name and formatted address
- Coordinates
- Rating and user-rating count
- Regular opening hours / open-now flag
- Price level and primary type
- Website and Google Maps URI

The field mask is intentional. Google requires a field mask for Nearby Search (New), and requested fields affect which SKU is billed. Photos and review text are not requested in this initial build. See the official API reference linked below.

## Current integration boundary

Implemented and ready to connect:

- Foreground location permission and current position retrieval
- Nearby café/restaurant/park/activity search
- Text search biased around the current location
- Place list, category chips, open-now client filter and map markers
- Selected-venue driving ETA/distance via Routes API
- External directions handoff

Still requires your own backend/provider configuration:

- Real user authentication and OTP delivery
- User profiles/photos, preferences persistence and profile verification
- Match ranking, like/pass APIs and mutual-match creation
- Secure real-time chat, message delivery, moderation and abuse tooling
- Persisted date plans and venue booking/confirmation workflow
- Gift product catalogue, merchant inventory and affiliate destination URLs
- Partner dashboard and venue payouts
- Remote notifications, analytics and admin moderation

The `Partner dashboard (web)` artboard is a web view concept and is not included in the Flutter mobile app.

## Structure

```text
lib/
  app/                         app shell and bottom-tab state
  core/
    config/                    runtime configuration
    location/                  permission and GPS service
    theme/                     YouMate design tokens and Material theme
    widgets/                   shared UI components
  features/
    auth/presentation/         welcome/login/register/OTP/profile setup
    discover/presentation/     discovery Cubit and profile cards
    places/
      domain/                  place entity and repository contract
      data/                    Google Places REST data source/model/repository
      presentation/            PlacesBloc, list/map and venue detail
    ideas/presentation/        date ideas and plan composer
    gifts/presentation/        gift catalogue and affiliate UI
    inbox/presentation/        inbox Cubit, messages and date-plan cards
    profile/presentation/      profile, preferences and safety centre
```

## References

- Google Places Nearby Search (New): https://developers.google.com/maps/documentation/places/web-service/nearby-search
- Google Routes API Compute Routes: https://developers.google.com/maps/documentation/routes/compute_route_directions
- Google Maps for Flutter setup: https://developers.google.com/maps/flutter-package/config
- Flutter BLoC: https://pub.dev/packages/flutter_bloc
