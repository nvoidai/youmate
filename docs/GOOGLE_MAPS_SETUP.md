# Google Maps + Location setup

## 1. Enable Google APIs

In Google Cloud Console, select the project, enable billing, and enable:

- Places API (New)
- Maps SDK for Android
- Routes API (driving ETA and road distance)
- Maps SDK for iOS

Create separate Maps SDK keys for Android and iOS. Create a separate Places REST key. Restrict every key to only the APIs and app identities it needs.

## 2. Android (Kotlin DSL)

Add the location permissions directly under the root `<manifest>` tag in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

Inside the `<application>` element, add the Maps SDK key metadata:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${MAPS_API_KEY}" />
```

Keep the actual key out of the manifest source. In `android/local.properties`, add a local-only value (do not commit the key):

```properties
mapsApiKey=YOUR_ANDROID_MAPS_SDK_KEY
```

In `android/app/build.gradle.kts`, read that property and expose it as a manifest placeholder. Add this near the top of the file:

```kotlin
import java.util.Properties

val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
```

Then inside the existing `android { defaultConfig { ... } }` block:

```kotlin
manifestPlaceholders["MAPS_API_KEY"] =
    localProperties.getProperty("mapsApiKey", "")
```

Set the app's `minSdk` to at least **24** for the current Google Maps Flutter package, and retain AndroidX. Do not replace the rest of Flutter's generated Gradle configuration.

## 3. iOS

In `ios/Podfile`, set the iOS deployment target to at least 16.0:

```ruby
platform :ios, '16.0'
```

Add a location usage explanation to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>YouMate uses your location only when you open Places to find nearby cafés and date locations.</string>
```

Add the Maps SDK key in `ios/Runner/AppDelegate.swift`:

```swift
import GoogleMaps
```

Then inside `application(_:didFinishLaunchingWithOptions:)`, before returning:

```swift
GMSServices.provideAPIKey("YOUR_IOS_MAPS_SDK_KEY")
```

For production, inject the key from an untracked Xcode configuration file or CI secret instead of committing it in the Swift source.

## 4. Places REST key

Run with the Places API (New) key:

```bash
flutter run --dart-define=GOOGLE_PLACES_API_KEY=YOUR_PLACES_REST_KEY --dart-define=GOOGLE_ROUTES_API_KEY=YOUR_ROUTES_REST_KEY --dart-define=GOOGLE_MAPS_SDK_CONFIGURED=true
```

Use a separate key for Places and Routes REST calls if you want independent API restrictions and quotas. Client-side keys are extractable, so a public app should call a small backend endpoint that holds the Places key. Do not use a broad unrestricted key in the app.

## 5. Permission behaviour

The app asks for foreground location only when the user opens Places. A route request is made only when a user opens a venue detail screen. It does not request background location. If permission is denied or GPS is off, the Places screen explains what to do and offers a retry. Exact coordinates are used for the Google nearby search and current-device map dot; the app does not publish or persist them in this starter.

## 6. Current field mask

`GooglePlacesRemoteDataSource` currently requests a defined mask for names, addresses, coordinates, ratings, open-now status, price level, primary type, website and Google Maps URL. Google requires a field mask for Nearby Search (New). The mask is kept explicit instead of using `*`, so the app does not request every available field by default.


## 7. Routes API driving estimate

The selected venue detail page requests `POST https://routes.googleapis.com/directions/v2:computeRoutes` with `travelMode=DRIVE` and `routingPreference=TRAFFIC_AWARE`. Its field mask is limited to `routes.duration,routes.distanceMeters`. This estimate is shown for the selected venue only; the app does not call Routes API for every place in the results list. If Routes API is not enabled or the key is not authorized for it, the detail page falls back to the Google Maps directions handoff.
