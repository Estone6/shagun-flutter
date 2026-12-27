# Shagun

A wedding planning app built in Flutter that you can play with. Spin the ring, throw the 3D objects about, shut the gift box, then book everyone for the big day.

<p>
  <img src="docs/open.gif" width="24%" alt="Pulling the lid onto a gift box, which then bursts open into the home screen">
  <img src="docs/ring.png" width="24%" alt="A diamond ring to spin">
  <img src="docs/pick.png" width="24%" alt="Picking from a pile of 3D objects">
  <img src="docs/book.png" width="24%" alt="The drummers, booked">
</p>

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install). It was built and tested with 3.50, so run `flutter upgrade` first if yours is older.

```bash
flutter pub get
flutter run
```

Only one package is used: `shared_preferences`, to save on the phone. There is no 3D engine: each object is a set of pictures taken from every side, and Flutter picks the right one as it turns.

## How it works

1. **The ring.** Flick it and it spins, clicks and throws sparks.
2. **Pick what you need.** Six objects fall in with real weight. Tap to pick, or throw them about.
3. **The gift box.** Your picks fly in. Pull the lid down to seal it.
4. **Home.** The box bursts open. One big object per page: swipe, or tap the small ones on top.
5. **Book someone.** See who is free, tap Book, and the header counts it. Change or cancel at any time.

The round button at the top right starts again from the ring.

## Make it yours

| To change | Open |
|---|---|
| Colours and text styles | `lib/core/theme.dart` |
| Services, people, prices and dates | `Help` in `lib/core/help.dart` |
| The currency | `rupees` in `lib/core/help.dart` |
| The wedding date | `wedding` in `lib/core/store.dart` |
| Weight, bounce and throwing | `_physics` and `drop` in `lib/features/scene.dart` |
| How the pages swipe | `tick` and `release` in `lib/features/pager.dart` |
| The words in the onboarding | `_words` in `lib/features/onboarding.dart` |
| The 3D objects | The pictures in `objects/`, and their sizes in `lib/core/frames.dart` |
| Logo | `tool/icon_test.dart`, then run `tool/icon.sh` on a Mac |
| App name | `ios/Runner/Info.plist` and `android/app/src/main/AndroidManifest.xml` |
| App id | Replace `com.example.shagun` |

## Before you publish an app with it

- **The people, prices and ratings are made up.** Connect your own list in `lib/core/help.dart`.
- **Booking is a demo.** Nobody is contacted and nothing is paid. Add your own service in `book` in `lib/features/pager.dart`.
- **The wedding date is a placeholder**, 48 days after the app is first opened. Add a date picker.
- **Data stays on one phone.** To sync it, replace `save` in `lib/core/store.dart`.
- **Android release builds use the debug key.** Set up [your own signing](https://docs.flutter.dev/deployment/android#sign-the-app).

## What's inside

| Folder | What it does |
|---|---|
| `lib/core/` | The objects, petals, services, theme, buttons and saved data |
| `lib/features/` | The onboarding and the home screen |
| `objects/` | The 3D objects, as pictures |
| `test/` | Run with `flutter test` |

## If something goes wrong

- **Running on a real iPhone asks for a team:** open `ios/Runner.xcworkspace` in Xcode, choose Runner, then Signing & Capabilities, and pick your team.
- **"Resource fork, Finder information" on a Mac:** iCloud tags files on the Desktop and in Documents. Move the project to another folder, such as `~/dev`.

## Licence

Free to use in your own personal and commercial apps. Please don't resell or republish the kit itself. See [LICENSE](LICENSE).

The fonts, Bricolage Grotesque and Inter, have their own licence, the SIL Open Font License. It is in `fonts/`.
