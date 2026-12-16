# Google Places API + Android Maps SDK setup

YouMate currently needs only two Google Maps Platform APIs:

1. **Places API (New)** – nearby-place and text search.
2. **Maps SDK for Android** – map tiles, markers and the user's map location.

Routes API is not used. Venue directions are handed off to Google Maps, and future live-location sharing will be handled separately.

## 1. Google Cloud setup

In Google Cloud Console:

1. Create or select the YouMate project.
2. Enable billing.
3. Enable **Places API (New)** and **Maps SDK for Android**.
4. Create two separate API keys.

### Places REST key

- API restriction: **Places API (New)** only.
- Used by the Dart Places REST client.
- Supplied at build/run time with --dart-define=GOOGLE_PLACES_API_KEY=....

### Android Maps SDK key

- API restriction: **Maps SDK for Android** only.
- Application restriction: Android apps.
- Android package/application ID in the current Gradle file: com.example.youmate.
- Add the SHA-1 fingerprint for the signing certificate used by the build.

To get the local debug signing SHA-1, run:

~~~bash
cd android
./gradlew signingReport
~~~

Use the SHA-1 shown for the debug variant when testing locally. Add the release signing certificate SHA-1 separately before production release.

Keep the keys separate. An Android-application-restricted Maps SDK key is not a replacement for the Places REST key sent in an HTTP request by Dio.

## 2. Add the Android Maps SDK key locally

The Android build reads the native key from android/local.properties. Flutter creates this file and stores local SDK paths there; **append** the key without removing existing properties:

~~~properties
MAPS_API_KEY=YOUR_ANDROID_MAPS_SDK_KEY
~~~

The repository's root .gitignore already excludes android/local.properties. Do not commit this file or the key.

The Kotlin Gradle file reads MAPS_API_KEY and supplies it as the MAPS_API_KEY manifest placeholder. The manifest contains only the placeholder:

~~~xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${MAPS_API_KEY}" />
~~~

You can also provide MAPS_API_KEY as an environment variable for CI builds.

## 3. Pass the Places REST key to Flutter

Run from the project root:

~~~bash
flutter run \
  --dart-define=GOOGLE_PLACES_API_KEY=YOUR_PLACES_REST_KEY \
  --dart-define=GOOGLE_MAPS_SDK_CONFIGURED=true
~~~

The two settings serve different purposes:

- GOOGLE_PLACES_API_KEY supplies the Places API (New) REST key to Dart.
- GOOGLE_MAPS_SDK_CONFIGURED=true tells the UI that the native Android Maps SDK key has been installed. It does not provide that key to Android; Gradle reads it from android/local.properties.

When running before the native Maps SDK key is configured, omit GOOGLE_MAPS_SDK_CONFIGURED=true. Places list search can still be tested, while the map setup panel remains visible.

## 4. Location permissions

The Android manifest already declares:

~~~xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
~~~

The app requests foreground location when the user opens Places. It does not request background location for this feature.

## 5. Directions and live-location sharing

The app does not call Routes API. The selected venue's **Directions in Google Maps** button opens an external Google Maps directions URL. Google Maps handles route calculation and navigation.

Person-to-person live-location sharing is a separate feature: it will require explicit user consent and a secure real-time service to send and receive location updates. The in-app Maps SDK can display those locations; Routes API is not required merely to display or share map positions.

## 6. API key safety

- Never paste an actual API key into String.fromEnvironment or bool.fromEnvironment.
- String.fromEnvironment receives the name GOOGLE_PLACES_API_KEY, not the secret value.
- Restrict the Places key to Places API (New).
- Restrict the Android key to Maps SDK for Android and the app identity.
- Set quotas and billing alerts.
- A key supplied through --dart-define is still extractable from a mobile app. Move production Places REST calls behind your backend before public launch.
- If a key has already been committed to GitHub, rotate it in Google Cloud Console. Deleting it in a later commit does not erase it from Git history.
