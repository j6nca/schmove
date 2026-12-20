# schmove
Small game inspired by Valorant satchels, made to explore and learn game dev

## Play the ascent

Open project/project.godot with Godot 4.1.4 and press F5. For the original
playground, open scenes/test_scene.tscn and press F6. Both use the new physics.

Start with A/D to walk and Space to jump. Climb the flowering vine with W/S.
Release both to hang, then step right at the top to unlock satchels.

Aim with the mouse. Left-click to throw,
then click again within three seconds to detonate. A green ring means the
blast can reach you. Dots suggest the initial launch arc before steering
or collisions. Throw down on gold, then walk a little past the satchel
for height or a full sprite width for distance. Land to rearm. R restarts
the tutorial.

After importing assets in the editor, run the traversal and recovery test
from the repository root with Godot on PATH.

    godot --headless --path project --script res://tests/climb.gd --fixed-fps 60

At the summit, stand in the gold doorway and press E to enter Rooftops. Reach the flag to finish. R retries the current stage.

Press Esc to pause and set camera zoom. The saved percentage multiplies each stage root’s base_zoom.

## The Undergrowth

Open scenes/undergrowth.tscn and press F6 to play the garden prototype.
Reach the mushroom bank using two slime launches. R retries and Esc adjusts zoom.
The usual F5 flow still opens the tutorial. See [the design brief](docs/design.md).

Run the crossing test from the repository root after importing the project.

    godot --headless --path project --script res://tests/garden.gd --fixed-fps 60

The source art lives in docs/undergrowth/sample.cjs. With pngjs available to Node,
run `node docs/undergrowth/sample.cjs --layers` to regenerate the game layers.

## Movement playtest

Jump within 90 ms after walking off an edge or press Space up to 100 ms
before landing. These assists are always on. Esc opens settings with a
mute switch and four independent experiments, all off initially.

- Variable jump height shortens a normal jump when you release Space early.
- Carry launch momentum adds 35% of same-direction horizontal speed, capped at 360 px/s.
- One extra air satchel allows a single follow-up throw after a launch. Landing refreshes it.
- Wall slide and jump slows ordinary falls against a wall while pressing into it.
  Press Space to kick away. Satchel flight retains its own steering until landing.

The switches persist locally. Leave them off to compare the baseline course.
Run the movement checks with Godot from the repository root.

    godot --headless --path project --script res://tests/movement.gd --fixed-fps 60
