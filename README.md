# Low-poly knight

This project started as a personal Unity template. Its main scene now lets you
control a rigged low-poly knight modeled from the front, side, and back views in
[the concept art](concept.png).

![Unity renders of the knight from the front, side, and back](Docs/Knight.png)

## Try it

1. Open the project in Unity **6000.7.1f1** and let the Package Manager resolve
   the dependencies in [Packages/manifest.json](Packages/manifest.json).
2. Open [Assets/Main.unity](Assets/Main.unity), press **Play**, and focus the
   Game view.
3. Use **WASD**, the **arrow keys**, or the **left stick** on a gamepad to move.
   The knight turns toward the direction of travel. Release the controls to
   return to idle.

Movement takes place on the XZ plane. W and Up move away from the camera
(+Z), and D and Right move toward screen right (+X). Diagonal movement has
the same top speed as movement along a single axis.

## Character and scene

The [Knight prefab](Assets/Knight/Knight.prefab) contains a single skinned
mesh with **2,727 triangles** and **26 bones**. The custom skeleton includes
bones for the eyes, helmet plume, scarf, and scabbard. The rig uses its own
bone hierarchy and does not support Humanoid retargeting.

| Asset | What it controls |
| --- | --- |
| [Knight.asset](Assets/Knight/Knight.asset) | Mesh geometry, vertex colors, bind poses, and skin weights |
| [Knight.controller](Assets/Knight/Knight.controller) | Transitions between [Idle](Assets/Knight/Idle.anim) and [Walk](Assets/Knight/Walk.anim), plus walk playback speed |
| [KnightMotor.cs](Assets/Knight/KnightMotor.cs) | Input System controls, acceleration, turning, and the Animator's `Speed` parameter |
| [KnightCamera.cs](Assets/Knight/KnightCamera.cs) | Smooth tracking of the knight by the orthographic camera rig |
| [Enamel.shader](Assets/Knight/Enamel.shader) | Faceted shading and highlights on the armor, cloth, and leather |
| [Courtyard.shader](Assets/Knight/Courtyard.shader) | World-space paving pattern and ground shadows |

To reuse the knight, drag the prefab into a URP scene. The movement script
drives the Transform directly with root motion disabled. It assumes flat
ground and has no obstacle collision or terrain following. The camera and
floor belong to the demo scene and are separate from the prefab.

In the Inspector, adjust **Speed** (default 1.35 units/s) and **Turn Speed**
(720°/s) on the knight. Adjust **Follow Time** (0.18 s) on **Camera Pivot**.

## Work history

### 2026-12-23 — Playable knight

- Replaced the template's material preview and placeholder UI in the main scene
  with the knight, a tiled floor, directional lighting, and a follow camera.
- Built the mesh from the three-view reference, rigged it, and saved it as
  native Unity assets. Adjusted the hair and helmet to prevent clipping.
- Authored looping idle and walk clips with breathing, blinking, arm swings,
  and secondary motion in the plume and scarf.
- Matched foot placement to the walking speed, corrected blink interpolation,
  and separated travel direction from facing to remove sideways drift on turns.
- Enabled SMAA on the main camera and disabled tone mapping through the
  scene's [volume profile](Assets/Knight/Palette.asset) to preserve the palette.
- Verified four-way keyboard movement, diagonal gamepad speed, camera tracking,
  blinking, and transitions back to idle in Play Mode. The final Unity Console
  check reported no errors or warnings.

### Template milestones

- **2026-12-23** — Updated the Editor version to 6000.7.1f1.
- **2024-02-05** — Added the material ball preview and URP setup.
- **2019-06-07** — Created the original Unity project template.
