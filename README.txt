# SIZZLING BITES — Godot 4 Android project

This is a playable 3D prototype project for Godot 4.3+.

## Open
1. Install Godot 4.3 or newer.
2. Extract this ZIP.
3. In Godot Project Manager choose **Import** and select `project.godot`.
4. Open the project and press **F6/F5** (Run Project).

## Controls
- Keyboard: WASD / arrow keys to move, E to interact.
- Touch UI: directional buttons and INTERACT.

## Gameplay
- Walk around a red-and-black restaurant inspired by the supplied reference photos.
- Cook grilled chicken/lamb, chicken tenders, yellow rice and white rice.
- Bring prepared food to the serving counter to earn cash and stars.
- The supplied portrait is used as a face texture on the chef avatar.

## Android APK export
This environment did not have Godot, Android SDK, or Godot Android export templates installed, so this ZIP is the editable project source, not a compiled APK.
To export:
1. Install Godot 4.3+ and matching export templates.
2. Install Android Studio / Android SDK and configure the SDK paths in Godot Editor Settings.
3. In Project > Export, add an Android preset, set package name (for example `com.sizzlingbites.game`), and configure a release keystore for a signed release APK.
4. Export the APK. Test on a real Android device.

This is an early playable 3D prototype. It uses procedural 3D geometry and is not yet a photorealistic commercial game. Detailed animated food models, realistic customer AI, licensed music, voice, and production QA are future development work.
