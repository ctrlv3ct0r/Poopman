# Poopman

A vertical, touch-first comedy game prototype for Android, built with Godot 4.3.

## Current prototype
- **EAT:** choose up to five random fridge products. Combinations influence the next two phases.
- **WAIT:** a hidden 5–85 second countdown runs while the player browses procedurally generated fictional news.
- **ALARM:** a three-second reaction window.
- **POOP:** tap challenge with a combination-dependent target.
- **CLEAN:** choose a toothbrush, toilet brush, or hand; the tool changes cleaning speed and quality.
- A successful run returns to the kitchen and starts the next cycle.

The news generator combines local text fragments and illustration prompts rather than bundling tens of thousands of static files. Its headline combination space exceeds 50,000 possible variants; it tracks used headlines during a play session. News illustrations are stylized editorial scenes and intentionally do not literally depict the headline.

## Build APK
Every push to `main` starts **Build Poopman Android APK**. The workflow downloads Godot 4.3 and its Android export templates, installs the Android SDK, exports a debug APK, and uploads it as the `Poopman-Android-APK` workflow artifact.

To download it: open the repository's **Actions** tab, select the latest successful build, and download the artifact named **Poopman-Android-APK**.

## Project layout
- `project.godot` — game project settings
- `scenes/main.tscn` — main scene
- `scripts/main.gd` — gameplay state machine and touch UI
- `scripts/news_generator.gd` — procedural news generator
- `scripts/scene_art.gd` — original vector-style scene illustrations
- `.github/workflows/android.yml` — Android build pipeline

This is the first playable prototype. Character animation, richer hand-drawn backgrounds, a real scrolling news timeline, sound, and polish are planned for subsequent iterations.
