# Immersive Museum App
Ifeoluwa Olusoga
CS 1635 MPX. 

A calm, floaty way to wander an art museum on your phone.

Demo video: screenshots/mpx_video.mp4
Repository: https://github.com/if30lusoga/museum_app

| Hub | Room | Artwork |
|---|---|---|
| ![Hub](screenshots/hub.png) | ![Room](screenshots/room.png) | ![Artwork](screenshots/artwork.png) |

| Error state | Empty state |
|---|---|
| ![Error](screenshots/error.png) | ![Empty](screenshots/empty.png) |

## App pitch

I was inspired by walking through the Carnegie Museum with a friend. I wanted to capture that feeling of moving through a space, but as an app, with a design and immersion focus first and the data second.

The full vision is bigger than what I could build here. Imagine putting on a VR headset. A calm piece of music plays in a white, floating hub, and you reach out and tap a room to be pulled into it. Inside, the music matches the period or style of the art: ancient music for an ancient piece, music from the era for a painting. Opening an artwork would take you to its time, and if you turned your head, the space around you would be a softly moving scene from that period. That is the app I would build with more time, and music for each room is the first thing I would add.

What I built is the part of that idea that works on a phone screen: the airy, floaty, transporting feeling. The hub is a plain white space with soft orbs that drift. Tapping one zooms you into a room, which is a wall of artworks you can drag around. Opening an artwork brings it to the center, floating, with a soft background drawn from its own colors. Long-pressing an artwork saves it. The rooms are Impressionism, Japanese Prints, and Modern Abstract. The art comes from the Art Institute of Chicago's public API, and the rest is interface design.

## Data source

The app uses the public Art Institute of Chicago API (api.artic.edu). It does not use Firebase. The API needs no key, so there are no secrets in this repo.

Each room is a search query sent to `/api/v1/artworks/search`, filtered to public domain works only. The app asks for the fields it needs: id, title, artist, date, image id, and the artwork's dominant color. Images are loaded from the museum's IIIF image server using each artwork's image id.

## MVVM architecture

```
  Views             HubScreen · RoomScreen · ArtworkScreen
                      │ read / watch          ▲ notifyListeners
                      ▼                       │
 ViewModel         GalleryVM
                      │ searchArtworks
                      ▼
 Service           ArticService ── compute(parseArtworks) ──► Artwork, ArtworkColor, Room
                      │ http
                      ▼
 Data              Art Institute of Chicago API
```

Models are plain data. The ViewModel holds all the logic and exposes immutable state. The views only read that state and call commands. They never touch the service or the API.

- **Models** (`lib/models.dart`): `Artwork`, `ArtworkColor`, and `Room`. Data only, with `fromJson` factories.
- **Service** (`lib/services/artic_service.dart`): calls the API through an injected `http.Client` and throws on any non-200 response. `ArticService` plays the role of the repository from lecture: the ViewModel never touches HTTP directly.
- **ViewModel** (`lib/viewmodels/gallery_vm.dart`): `GalleryVM` exposes loading, error, empty, the current room, the artworks, and the saved ids. The artwork list and saved set are unmodifiable, so a view cannot change them. State changes only through the commands `loadRoom`, `retry`, and `toggleSaved`, and the ViewModel imports no widgets, which keeps it testable.
- **Views** (`lib/ui/`): `HubScreen`, `RoomScreen`, `ArtworkScreen`, and shared loading, error, and empty views. They rebuild from ViewModel state with Provider (`watch`, `read`, and `Selector`).

## How the project meets the requirements

**Asynchronous programming and isolates.** All network work uses `async`/`await`. The API's JSON is parsed in a background isolate with `compute()`, so the UI stays responsive. The ViewModel also ignores slow responses if you switch rooms quickly, so an old result can never overwrite a newer one.

**Loading, error, and empty states.** Every room shows a spinner while loading. A failed request shows a message and a Retry button, and a room with no results shows an empty message. These share one look, and the messages are marked as live regions so screen readers should announce them.

**Advanced feature 1: animation.** The hub orbs drift on one slow looping controller. Tapping an orb zooms the next screen out of that orb. Artworks fly from the wall into the artwork view with a Hero transition, float gently, and cast soft shadows. Images fade in. 

**Advanced feature 2: gesture.** The room is a wall you pan by dragging. It is built with Flutter's `InteractiveViewer`, which also supports pinch-to-zoom, but I could not demonstrate that in the simulator. A tap opens an artwork and a long press saves it, which also triggers a haptic buzz on a physical device.

**Extra: screen reader support.** Orbs, tiles, and artwork details have Flutter Semantics labels and actions, so a screen reader can open and save artworks. Automated tests check the labels. I have not tested with VoiceOver or TalkBack on a physical device.

**Navigation and layout.** There are three screens: hub, room, and artwork, connected with the Navigator and custom fade-and-zoom transitions. The hub places its orbs as fractions of the available space, and the artwork details panel and the error and empty messages scroll instead of overflowing.

**Theming and polish.** A shared theme (`lib/theme.dart`) sets the colors, light text weights, app bar, and buttons, and a few widgets add their own colors on top. Text is dark grey or near-black on white or near-white surfaces. Text follows the system text size: orb titles shrink to fit their circle and the artwork details scroll. The app has an icon and a launch screen (a soft orb to match the hub), generated from the images in `assets/icon/`.

**Testing.** Tests live in `test/` and run with `flutter test`.

- `viewmodels/gallery_vm_unit_test.dart`: loading, errors, empty results, notifications, saving, and immutable state.
- `services/artic_service_unit_test.dart`: JSON parsing, the request that is sent, and a failed response.
- `widget/hub_test.dart`: every room has an orb, and tapping one opens the room.
- `widget/room_test.dart`: the loading, error, retry, empty, and loaded states.
- `widget/semantics_test.dart`: screen reader labels and actions.

A fake service stands in for the network, so the tests never make real requests. The widget tests use `pump` with a duration instead of `pumpAndSettle`, because the floating animations never stop.

![Passing tests](screenshots/flutter_tests.png)

## Known limits

- Saved artworks are kept in memory and reset when the app restarts.
- Some images occasionally fail to load, and the app shows a placeholder icon in their place.
- Artist and date text is shown as the museum wrote it.
- I developed and tested on the iOS simulator only. I did not test on Android.
- The code tries to respect the system's Reduce Motion setting, but it did not work when I tried it in the simulator.

## Build instructions and dependencies

You need Flutter with Dart 3.13 or newer. No API key is needed.

```
flutter pub get
flutter run
flutter test
```

Dependencies: `provider` and `http`. Dev only: `flutter_launcher_icons` and `flutter_native_splash` (they generate the app icon and launch screen), plus `flutter_test` and `flutter_lints`.

To regenerate the icon and launch screen after changing the images in `assets/icon/`:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Tested on the iOS simulator iPhone 17 pro max.
