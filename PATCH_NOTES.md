# Ghosts Patch Notes - 30 November 2026

## Jedi Powers - Battle Meditation and Electric Judgment
- Battle Meditation and Electric Judgment now work for Grand Master and Dark Lord
  Jedi. The client never learned those powers from the skill boxes, so using them
  answered "no such command" and nothing ever reached the server.
- Battle Meditation heals wounds, HAM damage and battle fatigue across your group
  and leaves a blessing on every member.
- Electric Judgment I and II are live in single-target and cone form:
  /electricJudgmentSingle1, /electricJudgmentCone1, /electricJudgmentSingle2,
  /electricJudgmentCone2.

## Force Power Animations
- Stock Force Lightning - every rank, single target and cone - and Force Choke
  now animate, along with every other Force power. Their command scripts named
  animation clips that do not exist in the game data
  (force_lightning_1_particle_level_1 and friends), so the client discarded the
  whole action - no pose, no effects.
- Force Lightning and Electric Judgment (all levels, single and cone) use the
  Force Lightning cast, Force Choke uses Force Choke, Force Throw uses Force
  Throw, Force Knockdown uses Force Push, and Force Weaken and Drain Force use
  Force Dampen.
- Mind Blast uses Force Illusion and Mind Trick uses Force Persuasion, Transfer
  Force and Force Revive channel, and Force Intimidate uses the combat
  intimidate. Battle Meditation keeps the Force Channel pose.
- NPC Force users cast the same commands, so their lightning, choke and throw
  animate as well.

## Player City Shuttleports
- A ticket bought at a player city's shuttleport now departs from that city.
  Terminals fell back to the nearest static starport - often kilometres away -
  whenever the city's own travel point had not registered yet.
- Terminals resolve their point from their building, themselves or the using
  player, register the city point on demand and force the ticket to depart from
  that terminal, so the shuttle can be boarded where it was bought.

# Ghosts Patch Notes - 25 November 2026

## Holocrons
- Holocrons now have a working **Recharge Force** radial option (right-click the
  holocron). Using it consumes the holocron and restores your entire Force bar.
- The refill is limited to once per hour per character.
- A holocron you can no longer study - because your stage is complete, or you are
  already a full Master - is now consumed for the same refill instead of being
  refused with no effect.
- If your Force is already full, or the hour has not passed, the holocron is kept.

## Force Lightning
- Force Lightning and Electric Judgment damage now scale with your Jedi path
  instead of sitting on the flat datatable values. Light and Dark share one
  multiplier; Grey Jedi, who receive no FRS council bonus, get a slightly higher
  one.
- After testing, the multiplier was halved, so lightning is stronger than before
  but no longer competing with a lightsaber hit for hit.
- **Force Lightning 2** (both single target and cone) now sets the target on fire,
  applying a burning damage-over-time effect, like the flamethrower attacks.
- Other Force powers (choke, push, and the rest) are unchanged.

## Mines
- Minefield detonations now hit for roughly twelve times their old damage, which
  puts a placed mine in the same range as a lightsaber hit instead of a few
  hundred points.

## Armour and Clothing Attachments
- Every armour and clothing attachment now rolls its skill modifier at the +25
  cap, whatever level the creature that dropped it was.
- This fixes the Nightsister stronghold, faction, and other low-level drops that
  were arriving as +6, +10 or +12 at best.

## Korriban - Temples and Tombs
- Creatures across the Korriban valley now stand on the real ground instead of
  floating or sinking into it, and the temples are populated inside as well as
  outside.
- The named Sith Lords have moved inside their tombs. Revan, Exar Kun and Darth
  Bane were standing in the courtyards; they now hold the halls of their own
  temples, each with a Sith Sorcerer and dark jedi guard.
- Exar Kun's tomb is fully occupied - the grand hall, both upper rooms and the
  lower level all have defenders.
- Every tomb now holds a second boss: a **Revan (Clone)** guards the inner hall
  alongside the tomb's named lord.
- Exar Kun now uses his own model instead of a cultist costume.
- Darth Bane has a custom look: black robe, hood, dark gauntlets and boots, on a
  larger frame than the other lords.
- Darth Bane was rolling his loot table twice per kill; he now rolls it once.

## Launcher 2.2.19
- The launcher now connects to the CU server, and the channel button reads
  **SWG GHOSTS - CU**.
- Existing 2.2.18 Windows installs update to 2.2.19 automatically on launch.
- The macOS builds stay on 2.2.18 for now.

## Fixes
- **Regain Consciousness** now works on incapacitated players instead of being
  applied to the corpse state and doing nothing.
