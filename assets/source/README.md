# Source assets

The mage animation sheets in `assets/game/mage/` use original AI-generated character art. The fireball frames were generated procedurally, and Godot draws the ward at runtime. The six mono WAV effects (`kindle`, `fireball`, `fire_hit`, `ward`, `ward_break`, `mage_hurt`) were synthesized for this project from oscillators and filtered noise.

- `huntress/` — Huntress by LuizMelo: https://luizmelo.itch.io/huntress. The included license identifies the pack as CC0.
- `ansimuz-legacy/` — Legacy Collection by Ansimuz: https://ansimuz.itch.io/gothicvania-patreon-collection. The downloaded archive includes a license PDF and an asset guide.
- `gothic-vampire/` — Gothic Vampire Undead Horde by assets2D: https://assets2d.itch.io/gothic-vampire-horde-pixel-art-2d-character-sprites. The free archive contains one character sprite sheet. The author describes the sample as free for prototyping; confirm its terms before release. AI-assisted graphics.
- `dark-fantasy-tileset/` — Dark Fantasy Side-Scroller Tileset by SakPix: https://sakpix.itch.io/dark-fantasy-side-scroller-tileset. The free demo contains one PNG sheet of tiles and props. The author states that the demo permits commercial use. AI-assisted graphics.
- `audio/impact-sounds/` — Impact Sounds by Kenney, 130 sound effects. CC0: https://kenney.nl/assets/impact-sounds. The original ZIP and its included license are retained.
- `audio/female-hurt/` — Female Hurt Grunts & Groans by AuraVoice (Nocturnal_Vanguard). CC0: https://opengameart.org/content/female-hurt-grunts-groans.
- `audio/male-hurt/` — Grunts of Male Death and Pain by thebardofblasphemy. CC0: https://lpc.opengameart.org/node/4089.
- `audio/jump-landing/` — Jump Landing Sound by MentalSanityOff, submitted by qubodup. CC0: https://opengameart.org/content/jump-landing-sound.
- `audio/dungeon-ambience/` — Dungeon Ambience by yd. CC0: https://opengameart.org/content/dungeon-ambience.
- `audio/sword-starninjas/` — 20 Sword Sound Effects (Attacks and Clashes) by StarNinjas: 10 sword attacks and 10 sword clashes, also suitable for metallic impacts or blocks. CC0: https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes.
- `audio/sword-swishes/` — Swishes Sound Pack by artisticdude: 13 light and heavy weapon swings. CC0: https://opengameart.org/content/swishes-sound-pack.
- `audio/metal-impacts/` — Metal Impact Sounds by BMacZero (Brian MacIntosh): 7 metallic impact sounds, potentially useful for armor. CC0: https://opengameart.org/content/metal-impact-sounds.
- `audio/wet-squish/` — 8 Wet Squish, Slurp Impacts by Independent.nu. The drain cue is a trimmed, slowed excerpt of `impactsplat07.mp3.flac`. CC0: https://lpc.opengameart.org/content/8-wet-squish-slurp-impacts.

Light swings use `swish-12.wav` and `swish-13.wav`, the knight's heavy swing uses `swish-3.wav`, and sword clashes use `sword_clash.4.ogg`. The armor hit and vampire takeoff use Kenney's `impactPlate_medium_002.ogg` and `footstep_concrete_000.ogg`. The vampire's hurt cue uses 6.925–7.41 seconds of `death pain grunts.wav`. The knight's slam uses a lower-pitched cut of `jumpland.wav`, the Terrible Knight's `player-JumpAttack.png`, and the Ground Explosion atlas from Ansimuz's Legacy Collection.

Original ZIPs are retained alongside their extracted contents. Source assets are local and excluded from Git and Godot import; copy selected files to `assets/game/` when they are used in the game.
