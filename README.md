# Scribbled To-Dos

<img src="docs/pip.png" alt="Pip, a small cartoon chef with a spatula" width="102">

An Android app that answers one question: **what should I be doing now?**

Pip looks at the time, where you are, what you've done lately and how you're feeling, then gives you one suggestion. Doing things earns coins, and coins buy treats you've made up yourself, plus real coffees and energy drinks from a limited weekly pool.

Everything stays on the phone. The app doesn't ask for internet access.

**Status:** stage 1 of [the plan](PLAN.md) is built.

## Working on it

```
flutter test
flutter build apk --release --target-platform android-arm64
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

- What Pip can suggest: `lib/logic/activities.dart`
- How Pip decides: `lib/logic/engine.dart`
- What Pip says: `assets/pip_lines.json`
- Pip's artwork: `lib/ui/pip.dart`, then `flutter test tool/make_icons_test.dart` to redraw the icon

If the build says "Unable to establish loopback connection", Java can't use the temp folder. Point it at another one that exists, with `-Djdk.net.unixdomain.tmpdir=<folder>` in `JAVA_TOOL_OPTIONS`.
