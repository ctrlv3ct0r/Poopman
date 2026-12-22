# Poopman

A vertical, touch-first comedy game for Android, built with Godot 4.3.

## Play loop

- **EAT:** choose up to five products from a photographed fridge scene. Selected products receive a gold highlight; combinations influence the toilet challenge.
- **WAIT / doomscroll:** a hidden 5–15 second timer runs while the player browses one fictional news story at a time inside the photographed phone screen. Swipe up for the next story and down to revisit the previous one.
- **ALARM:** a short reaction window before the door opens.
- **TOILET:** tap challenge on its own first-person toilet scene.
- **CLEAN:** choose a toothbrush, toilet brush, sponge, glove, or secret fork. Finger strokes erase a dedicated transparent stain layer; strokes are interpolated so fast swipes do not leave gaps.
- A completed cycle returns to the fridge for the next round.

## News content

The feed starts with a hand-written set of fictional local stories, then generates unique headline/body combinations from 36 subjects, 36 event hooks and 41 follow-ups: **53,136 possible combinations** before a generated combination is reused. News cards include category-specific editorial vector illustrations. No real-world wars or religious stories are used.

## Android build and regression checks

Every push to `main` runs the Godot 4.3 Android export and a headless regression test. The test checks:
- EAT selection hit areas and gold selection aura;
- WAIT phone-screen bounds, single-card navigation and generated-news variety;
- ALARM → TOILET transition and the dedicated toilet background;
- CLEAN stain-layer creation, actual pixel removal by a simulated scrub, and clean completion.

The APK is uploaded as the `Poopman-Android-APK` workflow artifact.

## Project layout

- `project.godot` — project and display settings
- `scenes/main.tscn` — main scene
- `scripts/main.gd` — gameplay state machine, input and UI
- `scripts/news_generator.gd` — hand-written and procedural news
- `scripts/scene_art.gd` — category-specific vector news illustrations
- `.github/workflows/android.yml` — Android export and regression pipeline
