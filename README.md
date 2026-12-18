# Nutrio

Nutrio is a mobile-first nutrition tracking app focused on clear, evidence-informed
guidance. The first milestone is a small Flutter app for manually logging meals
and tracking a daily calorie target. A C++ domain core is kept separate so it
can later support an API backend.

## Current milestone

- Flutter dashboard with a daily calorie summary and meal log.
- Add and delete meals, with local storage for meals and profile settings.
- Capture a meal photo or select one from the gallery; the photo is shown only
  for the current app session and is not uploaded or analyzed.
- Customize the local profile name, avatar, and avatar color.
- C++ tracker core for daily goals, meal entries, and remaining calories.
- No account sign-in, automatic photo recognition, medical advice, or server
  integration yet.

Calorie values are estimates, not medical measurements. The app does not infer
calories from photos; users enter and confirm meal names and estimates. Nutrio
is not a substitute for advice from a qualified health professional.

## Project layout

```text
apps/mobile/   Flutter application
backend/       C++ nutrition domain core
```

## Run the mobile app

Install Flutter, then run:

```sh
cd apps/mobile
flutter create --platforms=android,web .
flutter pub get
flutter run
```

For an installable Android preview, open the repository's **Actions** tab and
download the `nutrio-android-preview-apk` artifact from a successful **Android
app** workflow run. This is a debug build for testing, not a Play Store release.

## Build and test the C++ core

From the repository root, using a C++17 compiler:

```sh
g++ -std=c++17 -Wall -Wextra -Werror \
  -Ibackend/include \
  backend/src/nutrition_tracker.cpp backend/tests/tracker_test.cpp \
  -o /tmp/nutrio-tracker-test
/tmp/nutrio-tracker-test
```

## Planned milestones

1. Manual meal logging and daily progress (current).
2. Save photos locally and let users edit their daily target.
3. Add photo-assisted food estimates with explicit user review.
4. Add sourced, general nutrition education and privacy controls.
5. Evaluate professional consultations and trainer-created plans.
6. Consider an optional Pro tier after validating the product.

Every health-related feature should be transparent about uncertainty, avoid
diagnosis or prescriptive treatment, and be reviewed against reliable sources.
