# Schmove | Garden design brief

## Approved direction and current build

The [pixel-art sample](undergrowth/garden.png) and [sprite lineup](undergrowth/sprites.png) are the approved visual reference. Preserve the original tiny hero and mint slime. Use the restrained palette, bright turf, deep violet soil, overlapping teal grass and distant tree at a 320 × 180 reference scale. Celeste is the primary reference for readable environments and responsive movement. Schmove keeps its slime launches and consequential falls.

**Prototype 1 — The Undergrowth** is a standalone playable art test. Two jumps, three banks, a harmless ladybug, layered scrolling and moving foliage. No damage, upgrades or checkpoint state. The tutorial and Rooftops remain available. Next, watch players judge both gaps and track the slime. Tune readability before introducing dew hazards or changing launch physics.

The journey, run rules and upgrades below are design proposals.

## The promise

A villain shrinks you with a ray. With a backpack and a little mint slime, cross a garden where a flowerpot is a cliff and a falling drop of water can ruin a perfect jump. Beat the villain, retrieve the dropped ray and return to full size.

Keep the original character and slime. Make the climb medium-hard and learnable. The player should know where they meant to land, why they missed and what to try on the way back up.

## A proposed journey

Show a distinctive forked apple tree beyond the grass in the opening shot. A glint from the ray high in its branches gives the player a bearing. Bring that same tree closer throughout the game. After the finale, pull back to reveal how little ground the whole journey covered.

| Place | What changes | A moment to remember |
| --- | --- | --- |
| Broken pot | Learn walking, jumping, climbing a flowering vine and throwing slime. | The first launch clears a chipped rim and reveals the garden. |
| Grass and clover | Read a landing through moving scenery. Dew swells, flashes, then drops on a fixed rhythm. | Duck under a leaf, wait for the splash and launch through the opening. |
| Strawberry bed | Choose between a fast line over brambles and a detour to an upgrade. | A beetle charges along a runner. Bait it into breaking a brittle stalk. |
| Apple tree | Connect earlier moves vertically. Lower branches catch some misses and lead back to familiar routes. | Look down between branches and spot the starting pot. |
| Crown | The villain telegraphs ray shots across the branches. | Bait a shot into the ray's reflector, then launch to the exposed power cell. Repeat with tighter routes. Take the dropped ray with E. |

Treat the route and boss mechanics as pitches. Keep encounter timing reproducible. Give each threat a visible warning, a safe response and a consequence the player can anticipate. A first boss can be defeated entirely through movement. Decide whether a separate attack is worth adding after that test.

## Movement and difficulty

- Read the gap, place slime, move relative to it, detonate, steer, land and rearm. Preserve the same launch for the same setup. Give the slime a little anticipatory squash or chirp without delaying input.
- Keep the critical path fixed while learning what feels good. Try optional routes and item choices before adding randomness. Repeated attempts should reward memory.
- Design a fall map alongside each climb. Mark where a short miss, long miss and complete fall land. Let some bad jumps turn into improvised saves. Getting back to an earlier path can cost meaningful time.
- Start with two candidate checkpoint sites across the whole journey, after the grass and at the tree roots. Playtest the cost of falling before settling on the count. Neither a scene change nor a boss entrance should silently activate one.

## Run rules

**Agreed direction.** Every run starts hardcore-eligible. There is no difficulty switch. Checkpoints are sparse and optional. Large upgrades are optional too. A player can take upgrades and still qualify for hardcore.

**Proposed details.** Eligibility covers the main journey, starting at the tutorial door. Passing a checkpoint or inspecting it is harmless. Press E to inspect a seed lantern. Show “Lighting this lantern ends hardcore eligibility for this run.” Require a separate confirmation, default to leaving it unlit and ignore held input. Lighting it sets the respawn point and permanently ends eligibility for that run, even if it never saves the player.

| Checkpoint ever activated | Upgrade ever taken | Finish record |
| --- | --- | --- |
| No | No | Hardcore, no upgrades |
| No | Yes | Hardcore |
| Yes | No | Standard, no upgrades |
| Yes | Yes | Standard |

Track activation history separately from the current respawn location. Record upgrades separately from both. Show eligibility in pause and results. Persist the run across scene transitions, deaths and quit/resume. Only an explicit new run clears its history. Replace the prototype's scene reload shortcut before enabling run records.

Ordinary falls play out in the world. For an unrecoverable fall or defeat, return to the latest lit lantern or the garden entrance, retaining collected upgrades and eligibility history. This makes a checkpoint-free run costly without adding a one-life rule. Save and resume at the same safe position without granting a new respawn point. Decide whether defeated bosses stay defeated before implementing saves.

## Optional upgrades to prototype one at a time

| Reward | What the player gains | Why skip it |
| --- | --- | --- |
| Dandelion tuft | Hold jump while falling to glide for a short time once per landing. Releasing restores ordinary gravity. | A clean direct jump beats the climb to the seed head. |
| Slime bud | One extra midair throw before landing, available on deliberate input. | The side route takes time. Expert players might still collect it to open a faster line. |
| Acorn shell | Absorb one hazard hit, then recharge after a boss. | Confident players can skip the detour. |

Start with the tuft. Leave ordinary movement untouched when the ability is idle. Verify every required jump and boss with no upgrades, then look for interesting shortcuts with them. If an upgrade automatically changes a learned jump, revise it. Record pickup history even if a reward is later unequipped.

## Art checks

Use light moss for landable edges. Keep foreground plants below the launch path. Reserve pointed shapes for hazards, give the slime a contrasting outline, and test its smallest frame against the grass. Check camera movement at 75%, 100% and 130%. The earlier generated concept sheet is archived and superseded.

## Incremental build plan

Each row is a decision point. Stop and adjust if the test fails.

| Step | Build only this much | Ready to continue when |
| --- | --- | --- |
| 1. Garden art test | Recreate the approved two-gap sample in a separate test scene. Use the real sprites, a pot lip, one leaf, distant tree and one moving background layer. Keep collision and launch values identical. | A fresh player can identify both edges and track slime on the first throw. Compare a still and a moving pass at 75%, 100% and 130%. |
| 2. One complete crossing | Add a timed dew drop, a lower recovery route and a fast upper line. Give players a quick way to repeat it in development. | Watch three new players. Record where they aimed, why they missed, recovery time and whether their second attempt changes. Repeat the same input sequence to check consistency. |
| 3. Run state | Add a single lantern and pause status. Test passing, cancelling, confirming, death, reloading, resuming and starting over. | No accidental activation. Confirmed use survives reload. No-checkpoint play remains possible. |
| 4. Reward choice | Put the tuft on a visible detour. Time the direct and assisted routes. | Both are viable. New players can use the reward to recover and experienced players have a reason to skip it. |
| 5. Boss test | Build one beetle encounter with a warning, charge and recovery. Connect it to the crossing, lantern and reward. | Complete the sequence in all four run categories. The boss can be beaten with base movement and failures are understandable. |
| 6. Expand the climb | Map the full route in simple shapes, including falls. Add one region at a time, then the villain, ray pickup, return to size and results. | Finish an uninterrupted unassisted run. Verify each checkpoint, skip and return route. Polish scenery after route tests. |

## Questions for alignment

- Is the slime a companion that reforms after each blast, a gadget, or a garden creature we meet after shrinking?
- Should the villain feel like a comic backyard inventor or a genuinely menacing presence?
- Should defeat reset bosses, or should the main penalty be climbing back?
