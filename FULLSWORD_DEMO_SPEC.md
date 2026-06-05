# Full Sword Demo — Design Spec

## Vision
A physics-based melee combat prototype where emergent physics 
moments are a feature, not a bug. The target feeling is 
"oh my god, what the fuck" — unexpected, hilarious, amazing — 
while still being fair enough that players understand why they 
lost and can identify what they'd do differently.

## Design Pillars
- Skill reliably overcomes chaos
- Deaths are readable and instructive
- Easy to learn, hard to master — low skill floor, high skill ceiling
- Players feel powerful but fragile
- Physics chaos is the spice, not the main ingredient

## Combat Feel
- Short time to kill: 2 hits to critical zones, 2-5 hits to non-critical zones
- High tension, high stakes per exchange
- Every hit should feel meaningful and weighty
- Emergent physics outcomes are celebrated, not patched out

## Camera & Perspective
- Third person over the shoulder
- Camera awareness is part of skill expression

## Character System — Hybrid Ragdoll
- Locomotion is animation-driven (clean, readable, learnable)
- Ragdoll activates on significant hits (chaos on impact only)
- Upper/lower body split where needed to keep movement clean
- Zone-based damage model: head/chest = critical, limbs = chip

## Weapon System — Animated Swing + Physics Contact
- Weapon swings are animation-driven for responsive input
- On contact, weapon becomes a physics object
- Weapon has mass and momentum — it can get stuck, deflect, fly
- Emergent weapon behavior (spear pinning enemy to ground, etc.) 
  is intentional design space

## Prototype Scope (Phase 1)
- One playable character with hybrid ragdoll body
- One weapon (sword or spear — TBD)
- Basic hit detection with zone awareness
- Simple flat test environment with one obstacle
- Third person camera that follows the player
- Character falls, takes hits, goes ragdoll on significant impact

## Out of Scope for Prototype
- Enemy AI
- UI / menus / HUD
- Multiplayer
- Audio
- Visual polish
- Multiple weapons or characters

## Success Condition for Phase 1
Run the scene, swing the weapon at a static target or obstacle, 
see a physics-driven reaction that feels surprising and cool. 
One "oh my god" moment in the prototype = success.
