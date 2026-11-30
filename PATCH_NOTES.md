# Ghosts Patch Notes - 30 November 2026

## Pets Stay With You & Two-Handed Weapon Swaps
- Pets: a creature handler pet whose follow target was dropped (store and
  call, peace after combat, zone change) fell back to `PATHING_HOME` and
  walked to its stored spawn point - a Fambaa crossing half the map to its
  old lair. A pet with no follow object now follows its owner again.
- Weapons: equipping a rifle or carbine only emptied `hold_r` when swapping
  out the occupying weapon, but a two-handed weapon claims `hold_r` and
  `hold_l`, so anything in the left hand made the swap fail. Every slot the
  weapon claims is now cleared, and the displaced weapons are put back if the
  swap still cannot complete. Pistols, knives and knucklers are unchanged.
- Diagnostics kept in the tree: the login message lists what is in `hold_r`/
  `hold_l`, and `transferItemWeapon` logs each request plus the exact refusal
  reason, because weapons could not be equipped without a trace.
## Mission Waypoints & Two-Colour Armor
- Destroy missions: when a lair spawned, the mission waypoint and stored start
  position were given the terrain *height* as their ground coordinate, so the
  waypoint landed hundreds of metres from the lair. Waypoint, start position and
  lair now all use the ground coordinate.
- Armor colour: the colour window only edited one palette. It now offers the
  second palette after the first, so two-tone armor can have both slots
  recoloured (cancel to keep one colour).

## Marksman & Survival Knife Certifications (the live table)
- The earlier certification fix edited the skill table inside a TRE archive, but
  this server loads a loose `MMOCoreORB/bin/datatables/skill/skills.iff` that
  overrides every TRE, so nothing changed in game. That loose table now grants
  `cert_rifle_cdef`, `cert_pistol_cdef`, `cert_carbine_cdef` and
  `cert_knife_survival` at Novice Marksman, and `cert_knife_survival` at Novice
  Brawler.
- The client TRE (`ghosts19_jedi.tre`) carries the identical table so tooltips
  and the equip check match the server. Existing characters are re-granted their
  skill box contents on login.

## Council Gatekeeper Rank
- The Gatekeeper's final-trial check read the stored Force Rank number, which
  can lag behind the rank boxes a character holds, so a Council Leader was told
  "You are Rank 2 of 10 required". It now derives the rank from the rank boxes
  and writes the result back so every other check agrees.
- The alignment helper asked `getFrsCouncil()` twice and treated any non-zero
  answer as dark, so light-side Council members were given the Dark Council
  refusal text.

## Destroy Mission Spawns
- When no clear ground is found for a destroy mission lair the objective now
  falls back to the mission area centre instead of the last rejected position,
  which could be inside terrain or a structure.
- The mission waypoint and start position were being set from the transposed
  vector returned by the spawn search, moving the waypoint thousands of metres
  away from the lair. Both now match the lair's real position.

## Line of Sight
- A lair's nest/camp mesh no longer blocks line of sight, so creatures standing
  inside their own lair can be attacked instead of answering
  "You lost sight of your target".

## Novice Marksman Certification
- The CDEF rifle, CDEF carbine and CDEF pistol are the Novice weapon set, but
  Novice Marksman only certified the D18, DH17 and DLT20, so a fresh Marksman
  could not equip the rifles and pistols the game hands to novices. Novice
  Marksman now grants `cert_rifle_cdef`, `cert_carbine_cdef` and
  `cert_pistol_cdef` as well, and existing Marksmen pick them up on their next
  login.
- The shipped skill table was rebuilt at the same time: the copy in
  `ghosts19_jedi.tre` was truncated by 340 bytes, so the tail of the datatable
  was missing. The TRE now carries a complete, size-consistent table.

## Force Rank Challenge Timer
- The Force Rank challenge window is now 30 minutes instead of 60. The arena
  opening and closing cycle is unchanged.

## Enclave Council Trainers
- Council Elder, Jedi Grand Master, Dark Arbiter and Dark Council Sovereign were
  marked CONVERSABLE but had no conversation template, so clicking them did
  nothing. The enclave spawns now use light and dark variants that carry the
  Grand Jedi Master and Dark Jedi Lord trainer conversations and trainer types.

## Jedi Power Placement
- Battle Meditation and Electric Judgment were being handed out by the Grand
  Master and Dark Lord boxes, so a Jedi outside those trees had no way to learn
  them. Both powers now train on Novice Force Powers, and the Grand Master and
  Dark Lord boxes no longer grant them.
- The Force Lightning boxes no longer carry Electric Judgment either, so Novice
  Force Powers is the only source for both powers.
- The skills themselves reach the client through a new top-priority TRE
  (`ghosts19_jedi.tre`), and existing Jedi are re-granted their boxes on their
  next login.

## Speeders Park Level
- A stored vehicle kept the pitch and roll it had from the last ride, so calling it or
  stepping off could leave it standing straight up even on flat ground. It now spawns
  and parks level, still facing the rider's heading.

## Korriban Boss Ladder
- Revan, Exar Kun and Darth Bane are now a ladder rather than three similar
  fights: Revan 340, Exar Kun 390, Darth Bane 450, each with more health, damage
  and resists than the one before.
- A Sith Sorcerer warden guards each tomb's entry hall, so a named Sith Lord is
  never the first fight in a temple. Dark Jedi Masters rank above Sentinels at
  305, and Darth Bane's throne hall in the Sith Academy is now shared with a
  sith dragon.
- Respawns: Revan and Exar Kun 10 minutes, Darth Bane 15 minutes.
- Revan drops his robe 40% of the time, his cape 15%, and a named crystal on
  every kill. Exar Kun always drops Kun's Blood crystal, has a 30% holocron
  roll and a named crystal on every kill. Darth Bane drops Bane's Heart crystal
  50% of the time, a dark holocron on every kill and a named crystal on every
  kill.

## Korriban World Spawns
- Dozens of Korriban spawns were dead on arrival: the planet's spawn file listed
  them in a table the spawn engine never reads (it only loads `lairSpawns`), so
  the dark jedi, mutant and apex entries never appeared anywhere on the planet.
- They now spawn through real lairs - the dark jedi temple lairs that were
  configured but never referenced, a new apex lair of terentatek and a mutated
  rancor, a dark side essence lair, and a rare sith dragon lair in the wilds.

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
- Electric Judgment (all levels, single and cone) shares that cast; Force Throw
  uses Force Throw, Force Knockdown uses Force Push, and Force Weaken and Drain
  Force use Force Dampen.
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
