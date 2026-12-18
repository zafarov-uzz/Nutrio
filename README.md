# Nutrio

Nutrio is a mobile-first nutrition tracking app. The current milestone is a
small Flutter app for manually logging meals and tracking a daily calorie
target. A C++ domain core is kept separate so it can later support an API
backend.

<!-- Add 2-3 screenshots here, e.g. ![Dashboard](docs/dashboard.png) -->

## Current milestone

- Flutter dashboard with a daily calorie summary and meal log.
- Add and delete meals, with local storage for meals and profile settings.
- Capture a meal photo or select one from the gallery; the photo is shown only
  for the current app session and is not uploaded or analyzed.
- Customize the local profile name, avatar, and avatar color.
- C++ tracker core for daily goals, meal entries, and remaining calories.

Not included yet: account sign-in, automatic photo recognition, medical advice,
and server integration.

Calorie values are estimates, not medical measurements. The app does not infer
calories from photos; users enter and confirm meal names and estimates. Nutrio
is not a substitute for advice from a qualified health professional.

## Project layout

```text
apps/mobile/   Flutter application
backend/       C++ nutrition domain core
```

## Run the mobile app

Requires Flutter (see `pubspec.yaml` for the supported SDK version).

```sh
cd apps/mobile
flutter pub get
flutter run
```

If the `android/` and `web/` folders are missing, generate them first with
`flutter create --platforms=android,web .` before `flutter pub get`.

For an installable Android preview, open the repository's **Actions** tab and
download the `nutrio-android-preview-apk` artifact from a successful
**Android app** workflow run. This is a debug build for testing, not a Play
Store release. Artifacts expire after a while, so re-run the workflow if the
download is gone.

## Build and test the C++ core

Requires a C++17 compiler. From the repository root:

```sh
g++ -std=c++17 -Wall -Wextra -Werror \
  -Ibackend/include \
  backend/src/nutrition_tracker.cpp backend/tests/tracker_test.cpp \
  -o nutrio-tracker-test
./nutrio-tracker-test
```

On Windows, run `.\nutrio-tracker-test.exe` instead.

## Roadmap

<!-- Write your own plans here, e.g. how the C++ core will connect to the app. -->

## License

<!-- Add a LICENSE file and name it here. -->