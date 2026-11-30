# NewsCloud

NewsCloud is a Flutter news reader for browsing English-language headlines from GNews. Browse by topic, read a summary with its publication date and source, and open the original story on the publisher's website.

## Features

- General, Business, Technology, Sports, Health, Science, and Entertainment feeds
- Article details with headline, summary, image, source, date, and a browser link
- Pull-to-refresh, a toolbar refresh button, and retry for failed requests
- Loading, empty, and error states, plus fallbacks for unavailable images
- Responsive Material 3 layout with system, light, and dark appearance options
- A ten-minute in-memory cache per category and reuse of requests already in progress

## Screenshots

Captured on an Android emulator using sample headline responses. The Landsat maps are by Robert Simmon using Landsat Program data. [NASA Science](https://science.nasa.gov/climate-change/faq/can-you-explain-the-urban-heat-island-effect/)

<p>
  <img src="docs/screenshots/headlines-light.png" alt="Headline feed in light mode" width="270">
  <img src="docs/screenshots/article-dark.png" alt="Article details in dark mode" width="270">
</p>

## Technology and architecture

| Area | Implementation |
| --- | --- |
| UI | Flutter and Material 3 |
| Language | Dart |
| Headlines | GNews Top Headlines API via `package:http` |
| Publisher links | Flutter's `url_launcher` plugin |
| Tests | `flutter_test` with mocked HTTP responses |

```text
lib/
  main.dart       App entry point, themes, and appearance controls
  models/         Article parsing and web URL validation
  services/       GNews requests and category cache
  screens/        Headline feed and article details
  widgets/        Article cards, metadata, images, and category chips
test/            Parsing, service, and widget tests
```

## Installation

Install Flutter 3.41 or later with Dart 3.11 or later. Set up an Android emulator or another Flutter target, then clone the repository and install its dependencies.

```sh
git clone https://github.com/Moath-c/News-Cloud-App.git
cd News-Cloud-App
flutter doctor
flutter pub get
```

## GNews API configuration

Create an API key in the [GNews dashboard](https://gnews.io/). Supply `GNEWS_API_KEY` as a Dart define when running locally. The file form keeps the value out of the command itself.

1. Create a local file called `dart-defines.local.json` at the root. Git ignores this file.
2. Save this JSON with your own key in place of the placeholder.
3. Start the app using the file.

```json
{
  "GNEWS_API_KEY": "REPLACE_WITH_YOUR_KEY"
}
```

```sh
flutter run --dart-define-from-file=dart-defines.local.json
```

Flutter also accepts `--dart-define=GNEWS_API_KEY=REPLACE_WITH_YOUR_KEY`. The app reads either form with `String.fromEnvironment`. Keep the key out of source, logs, screenshots, and shared build artifacts. A key supplied at build time can be recovered from a distributed client, and requests from a web client expose the key to the browser. A production deployment should keep the key on a server you control.

## Known limitations

- Availability, request limits, headline freshness, and web cross-origin access depend on your GNews plan. Some publisher images may also be blocked by the browser. [GNews plans](https://gnews.io/#pricing)
- Each feed requests up to ten English-language headlines. Articles are displayed as summaries, and the publisher's website may require a subscription.
- Cached articles and a manually selected theme last for the current app session. The app does not store an offline archive.

## Testing

Automated tests use mocked responses and run without a GNews key.

```sh
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

The debug build above can verify compilation without a key. To exercise the live feed on an emulator, use the run command from the configuration section.
