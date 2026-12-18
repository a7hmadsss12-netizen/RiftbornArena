# Riftborn Arena — prototype 0.3.0

An original offline Android 3D arena fighter, built with Godot 4.8 / GL Compatibility. All models, environments, mechanics, effects, and character identities are original.

## What's new
- Three playable fighters: Kael (storm), Vesper (ember), and Sera (moon).
- Refined character geometry, clothing, armor, hair, faces and energy forms.
- Character-specific signature attacks: storm projectile, falling meteors, converging moon prisms.
- Five-hit normal combos and seven-hit transformed combos, guard break, timed guard, counterattack and quick escape.
- 20-second Rift Form with new armor, glow, and energy constructs.
- Best-of-three duels, difficulty selection, and training.
- Revised arena foliage, lighting, shadows and material effects.
- Right-aligned main menu, combat buttons and pause control; movement stick remains on the left for two-thumb play.

## Touch controls
Move/orbit with the left stick. HIT chains strikes, RUSH closes distance or evades while moving sideways/back, JUMP leaps, GUARD blocks, CHARGE replenishes Flux, BOLT uses 22 Flux, NOVA uses 65 Flux for a signature attack, SHIFT activates Rift Form at 100 Surge, PHASE uses a regenerating quick-escape charge. Hold GUARD and tap HIT for a counter. Pause with the icon at upper right.

Desktop: WASD, J, K, Space, Shift, C, L, I, U, E, Enter, Esc.

## Build and test
Open project.godot with Godot 4.8. Install matching Android templates, Android SDK build-tools 36.1.0 and command-line tools, and Java SDK. Use the Android export preset for an arm64 debug APK.
- Smoke test: `godot --headless --path . -- --smoke-test`
- Gameplay regression: `godot --headless --path . --script res://tests/gameplay_test.gd`

Package ID: com.riftborn.arena; version 0.3.0, code 3. Original debug signing key retained for upgrade compatibility. Key and APK are not tracked in Git. Desktop rendering and scripted gameplay have been tested; physical Android device performance remains unverified.

Font licenses in fonts/: Barlow Condensed and Bebas Neue, SIL Open Font License.
