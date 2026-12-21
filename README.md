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

At the summit, stand in the gold doorway and press E to enter Wall Garden. Its upper gate leads to Rooftops. Reach the flag to finish. R retries the current stage.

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
- Second slime orb provides a second throw per landing. Only one slime can be deployed at once.
- Wall grip and jumps enables the Wall Garden moves in other stages.

The extra orb resets on retry or stage change. Other switches persist locally. Leave them off to compare the baseline course.
Run the movement checks with Godot from the repository root.

    godot --headless --path project --script res://tests/movement.gd --fixed-fps 60

## Wall Garden

Open scenes/wall_garden.tscn and press F6 to start directly. This practice room
enables wall moves and lends a second orb on the launch shelf. It leaves your
saved settings alone. Every mint orb represents one unspent satchel. The
next click always detonates a deployed slime before you can throw another.

1. Jump into the first bank. Press into it to slide, or hold Shift to grip.
   Use W to climb over the lip and S to descend. A full grip lasts five
   seconds at rest or 1.5 seconds climbing. Descending is free.
2. Climb the tall wall to the lower gold mark. Shift + Space hops up for
   35 stamina. Press away + Space to kick off for free. The bar turns
   yellow below the jump cost and red below 20% stamina.
3. Throw straight down on the gold stripe. Step a little right and detonate.
   Hold Shift to catch the wall. Aim down into it, throw and blast back
   toward the gate. A stuck slime thrown from a grip gives an outward push
   while you hold the same wall. The dots preview that launch.

Catching a wall works even without ammo. Only landing restores both resources.
R restarts this room. To check the whole route and exhaustion behaviour, run

    godot --headless --path project --script res://tests/walls.gd --fixed-fps 60
