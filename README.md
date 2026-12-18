# Riftborn Arena — prototype 0.2.0

Original offline Android 3D arena fighter, built with Godot 4.8 / GL Compatibility.
This version rebuilds both character models with custom contoured meshes, facial features, sculpted hair locks, tailored clothes, moving scarves and energy-form armor. The arena has a custom procedural stone material, mountain silhouettes, leafy trees, gates and cloud/sunset sky shader. Original stylized shaders use toon shading and ink outlines. All models and game mechanics are original; no assets from other games are included.

Controls: left stick moves/orbits; HIT chains five attacks, including a launcher and finishing blow; RUSH closes distance, or evades while moving sideways/back; JUMP; GUARD hold; CHARGE hold to replenish Flux; BOLT 22 Flux; NOVA 65 Flux; SHIFT at 100 Surge for 18-second Rift Form; PHASE has three replenishing quick escapes. Tap the pause icon to pause. Switch fighter in main menu.
Desktop: WASD, J, K, Space, Shift, C, L, I, U, E, Enter, Esc.

Open project.godot with Godot 4.8. Install its matching Android templates, Android SDK build-tools 36.1.0 and command-line tools, and a Java SDK. Use Android export preset for arm64 debug APK.
Smoke test: godot --headless --path . -- --smoke-test
Package ID com.riftborn.arena; version 0.2.0, code 2, same debug signing key as v0.1. Physical phone and GPU rendering have not been tested in this environment.

Font licenses in fonts/: Barlow Condensed and Bebas Neue, SIL Open Font License.
