# PlayGround

<!-- omgithub:readme:start -->
## 🚀 Build, play, and remix with OMGithub

**Created using [OMGithub.com](https://go.ondev.store/).**

[![OMGithub](https://img.shields.io/badge/OMGithub-Open%20project-orange?style=for-the-badge)](https://go.ondev.store/sangohanoasis-netizen/PlayGround)
[![GitHub](https://img.shields.io/badge/GitHub-Source-181717?logo=github&style=for-the-badge)](https://github.com/sangohanoasis-netizen/PlayGround)

- 🎮 [Open the project](https://go.ondev.store/sangohanoasis-netizen/PlayGround).
- ✨ [Remix this project](https://go.ondev.store/sangohanoasis-netizen/PlayGround?remix=1).
- 💻 [Explore the source](https://github.com/sangohanoasis-netizen/PlayGround).
- 🛠️ [Check build runs](https://github.com/sangohanoasis-netizen/PlayGround/actions).
- 🐛 [Report an issue](https://github.com/sangohanoasis-netizen/PlayGround/issues).
- 👤 [Explore the creator's projects](https://go.ondev.store/sangohanoasis-netizen).
- 🌍 [Create with OMGithub](https://go.ondev.store/).
<!-- omgithub:readme:end -->

## Real Life RP — Rivière

An offline-first, touch-friendly top-down life simulation. Open `index.html` in a modern browser, or serve the project over HTTP to enable the offline service worker and install prompt. Progress is saved automatically in the browser on that device.

### Android APK

The game is packaged as a Capacitor Android app (Android Studio and Android SDK required to build the APK):

```sh
npm install
npm run android:add       # first time only; creates the native Android project
npm run android:sync      # rebuilds bundled offline web assets and syncs Android
npm run android:build     # syncs and builds the debug APK (prefers Java 21)
npm run android:open      # open in Android Studio, or use Gradle below
```

The debug APK is generated at `android/app/build/outputs/apk/debug/app-debug.apk`. For release distribution, configure signing in Android Studio. No network connection is required during play.

### Controls

- Touch joystick to move; hold **↗** to run.
- **AGIR** talks to nearby residents and enters places; vehicle button boards nearby cars.
- Phone provides jobs, bank, housing, needs, contacts and GPS.
- Keyboard: WASD/arrows to move, `E`/Enter to interact, Shift to run.

This first playable slice includes 30 autonomous residents, a compact town, 10 jobs, vehicle driving, bank, rental/purchase housing, needs, business, offline saving and a day/night cycle. It is a deliberately scoped foundation rather than a claim that the much larger requested full-life simulation is already complete.
