# Emerald Lens
A player sprite mod for gen1recomp: FireRed, LeafGreen, Ruby, Sapphire and Emerald, and Red, Blue, Yellow, Gold, Silver and Crystal, and now HeartGold, SoulSilver, Black and White. Needs gen1recomp 0.4.35 or newer.

<img width="960" height="641" alt="Kris" src="https://github.com/user-attachments/assets/ed42d94d-aaf5-41b7-b022-cbf9bb71f996" />
<img width="1022" height="676" alt="krisfrlgow1" src="https://github.com/user-attachments/assets/fc2a50e5-a031-4e75-b665-75286d963de0" />
<img width="989" height="657" alt="krisfrlgtc" src="https://github.com/user-attachments/assets/ad6a854c-98f5-4937-8445-572a1665de4d" />

Emerald Lens is the Gen 3 companion to [Crystal Lens](https://github.com/dburton95/crystal) and uses the same character folder format. Each mod reads only its own `assets/sprites` folder, but a character folder can be copied between them unchanged: Crystal Lens uses its Game Boy art and Emerald Lens uses its `gen3` art, so one folder can carry both and be copied into each mod. A folder with only Game Boy art works here too, as a Game Boy look (see **Game Boy looks** below). You can keep both mods enabled: in the Game Boy games Crystal Lens (version with the LENS screen) stays in charge, and this mod's looks join its **FRONT SPRITE** lists (the Game Boy ones it doesn't have already); pick one there and Emerald Lens draws your player. With an older Crystal Lens, or without it, Emerald Lens has its own **R/B/Y** and **G/S/C** rows, which start **OFF**.

## Features
* Replaces the player everywhere Gen 3 draws them: walking, running, biking, surfing, fishing and other overworld poses, the battle back pic and throw, the front pic (Hall of Fame, battle intro), the trainer card, the new-game intro, the map icon, and riding the bird in FRLG's Fly. The cable car up Mt. Chimney shows your look too. That scene draws with the GBA's 15 colours a sprite, so a look with more is cut down to 15 there.
* Optional extras: the surf blob, the Fly bird and the Bag, plus a dive blob for Ruby/Sapphire/Emerald, which the games don't have.
* Pick a character for FireRed/LeafGreen and for Ruby/Sapphire/Emerald separately, so a character only needs art for one of them.
* Per-character gender: replace the boy, the girl, or both, or set **GENDER** to **MY SAVE** to use any look on whichever save you have.
* A **LENS** screen on the START menu and the OPTION menu: pick your character, look, rival and text with a preview of the look (see **The LENS screen** below).
* A rival of your choosing: any character can stand in for Blue, or for May/Brendan, with the rival's own looks and fallback (see **The rival** below).
* Gendered text follows your characters: girl or they/them wording where the game assumes a gender, for the player and the rival (see **Text** below).
* The other Gen 3 games' players: RED and LEAF from FireRed/LeafGreen in Ruby/Sapphire/Emerald, and Emerald's BRENDAN and MAY in FireRed/LeafGreen, all four in the Game Boy games too, read from your own copies of those games (see **Players from the other Gen 3 games** below).
* DS players and rivals: ETHAN, LYRA and SILVER from HeartGold/SoulSilver, LUCAS, DAWN and BARRY from Diamond/Pearl/Platinum, NATE, ROSA, HUGH, HILBERT and HILDA from Black 2/White 2, in every game, read from your own dumps through [Prism Importer](https://github.com/ElvieBlooms/prism_importer) (see **Players from the DS games** below). HILBERT, HILDA, NATE and ROSA also have an **HGSS** look drawn in Gen 4 style, which needs no dump.
* Game Boy looks: drop in a folder from Crystal Lens and its battle art is used as it is; Red's, Gold's and Kris's Game Boy walking and biking sprites come from your own copies of those games (see **Game Boy looks** below).
* Falls back sheet by sheet: the selected look, then the same character's other looks of the same generation, then its other looks, closest generation first, then the game's own sprite. Draw as much or as little as you like.
* Your looks in the Game Boy games: Gen 3, Gen 4 and Game Boy looks walk, bike, surf and fish in Red/Blue/Yellow and Gold/Silver/Crystal too, in full colour, with their battle pics and trainer card, and Blue or Silver can wear a look as your rival (see **Looks in the Game Boy games** below).
* Achievements: with [Recomp Achievements](https://github.com/ElvieBlooms/recomp_achievements) installed, 13 of its own on a **LENS** tab (see **Achievements** below).
* Sprite tools to draw from the game's own sprites and pack your art (`tools/sprite-templates`).

## Adding a character
Each look is a folder at `assets/sprites/FOLDER_NAME_HERE` (no spaces in the folder name) with a `meta.json`, using the same keys as Crystal Lens:

```json
{
  "label": "KRIS",
  "character": "KRIS",
  "genderMode": "girl",
  "credit": ["RSE by richardPT", "FRLG by FourLeafSunny"]
}
```

* `label` is the look's name in the options menu. Crystal Lens's newer `packLabel` works too, when there's no `label`.
* `character` groups several looks under one character; each look is then a **LOOK** choice. A folder without it is its own character.
* `genderMode` picks which player gets replaced:
  * `"girl"` replaces Leaf (FireRed/LeafGreen) or May (Ruby/Sapphire/Emerald).
  * `"boy"` replaces Red or Brendan.
  * `"enby"` replaces both, so the player looks like the character whichever gender is picked, and with **TEXT** on the game's gendered lines use they/them wording. The Hoenn rival battles with the player's portrait and shares the fishing, underwater and watering sprites, so for those an enby character only takes the gender actually picked, and the rival stays themselves.
  * Players don't need to edit this to use a look on the other gender's save: **GENDER** in the options (or on the LENS screen) set to **MY SAVE** does that (see the options below).
  
  Left out, it's `"girl"`, the same as Crystal Lens. The game still asks boy or girl at the start, so pick the one that matches your character (any choice works for enby).
* `generation` (optional) is `3` for art in the games' own style or `4` for bigger DS-style art (HGSS/DPPt sprites, usually on the 32-wide sheets). It only decides fallback order: a missing sheet is taken from the character's looks of the same generation first, then from its other looks, so a Gen 4 look borrows from other Gen 4 looks before Gen 3 ones. Left out, it's `3`. Game Boy looks count as `2` (or `1`, if you set it).
* `nameChoices` (optional) is Crystal Lens's list of name choices. Emerald Lens uses the first one as the rival's name in Ruby/Sapphire/Emerald (see **The rival**); left out, the rival takes the character's name. Gen 3 names are 7 letters at most, so a longer one is cut.
* `borrow` (optional) says where the art a look doesn't draw comes from, instead of the game's own player. That's for a look that's only part of a set, like a new character with walking sprites and an intro pic and nothing else:

  ```json
  "borrow": { "default": "ASH", "battle": "kris_blue" }
  ```

  Each value is a character (its default look in that game) or a look's folder name. `default` covers every kind of art, and the others cover one kind each: `walk` (`walk.png`, running included, and `decorating.png`), `bike` (`bike.png`, `acroBike.png`, `vsSeekerBike.png`), `surf` (`surf.png`, `underwater.png` and the surf and dive blobs), `fishing`, `fieldMove` (`fieldMove.png`, `watering.png`), `fly` (`flyBird.png`, `bird.png`), `battle` (`back.png`), `front` (`front.png` and the FR/LG rival pics), `intro` (`intro.png`), `mapIcon` and `bag`. `overworld` covers walk, bike, surf, fishing, field move and fly at once. The look's own files always come first, then what it borrows, then the character's other looks, then the game's own sprite. Players can change any of this on the LENS screen's MIX page.
* `credit` (optional) names the artists, as a list of lines. The LENS screen shows it under the look and in full on its CREDITS page; it also keeps the credit with the art wherever the folder is copied. Please fill it in when you share a look made from someone else's sprites.

Keep `meta.json` valid JSON: a trailing comma after the last item (`"...",]`) makes it unreadable, and the look falls back to its folder name and `"girl"`.

A folder copied from Crystal Lens works as-is: with a `gen3` folder it's a normal look, and without one it's a Game Boy look.

Gen 3 art goes in a `gen3` subfolder, one per game family, since their sheets are different sizes:

```
assets/sprites/<folder>/
  meta.json
  gen3/
    frlg/     FireRed and LeafGreen
    rse/      Ruby, Sapphire and Emerald
```

The options menu has a section for each family, **FR/LG** and **R/S/E**, each with a **CHARACTER** choice, a **LOOK** choice when that character has more than one look, and **GENDER**: the selected look's own gender (**GIRL**, **BOY** or **ENBY**, both), or **MY SAVE**, where the look replaces whichever player your save picked, so a girl look like KRIS shows on a Brendan save without editing `meta.json`. MY SAVE only changes the sprites: the text still follows the look's `genderMode` (girl and boy looks keep the game's own text), and before there's a save the look stands in for both, as an enby look does. It's one setting per family, kept when you change character or look. A look only shows up for a family it has a folder for, so a character drawn for just FireRed/LeafGreen is only offered there, and you can use different characters for each. Pick **OFF** to keep a family's own player. Under the rival rows, **TEXT** turns the gendered text on or off (see **Text** below).

### Importing looks from a zip

You don't have to put looks in the mod's folder by hand, which isn't possible on a phone, and an update replaces that folder anyway. Instead, zip up one or more look folders and import the zip from the launcher: open Emerald Lens in the mod menu and pick the zip for **Look pack (.zip)**. Next time the game starts, its looks show up in the options and on the LENS screen next to the built-in ones.

* The folders inside the zip are laid out the same as `assets/sprites/`, one per look. They can sit a few folders down (a zip of `assets/sprites/` works), and a zip of just one look's files is fine too. A folder counts as a look when it has a `meta.json`, a `gen3` folder or Game Boy art.
* The launcher keeps the import when the mod updates, and the mod keeps its own copy of every zip you've imported, so the looks stay.
* To add more, import another zip. Its looks join the ones you already have, and where two zips have a folder with the same name, the newer zip wins. An imported look also wins over a built-in look with the same folder name, so you can patch one.
* To clear them all, remove the import in the launcher.
* A zip can be up to 64 MiB. Each new zip is unpacked once, into the mod's own cache.
* This needs a normal install. A portable install keeps the cache somewhere the game can't load pictures from, so there the import is skipped (the log says so) and looks go in `assets/sprites` as before.

### The rival
Under GENDER, **RIVAL** picks a character for your rival, with **RIVAL LOOK** when it has more than one look. It can be any character, the same one as the player too, and it falls back sheet by sheet like the player does. **OFF** (the default) keeps the game's own rival.

* **Ruby/Sapphire/Emerald:** the rival is whoever you didn't pick (May when you play Brendan, and the other way round), so the rival character takes that gender: walking, Mach and Acro Bike, surfing and field moves (from `walk.png`, `bike.png`, `acroBike.png`, `surf.png`, `fieldMove.png`), and the battle pic (`front.png`). The look's `genderMode` doesn't matter for the art (the text follows it). With **TEXT** on, the rival is also called by the look's name instead of MAY or BRENDAN: in what they say, in `{RIVAL}`, on the POKéNAV and in battle. The name is the look's first `nameChoices` entry, or else the character's name. Before there's a save the rival isn't shown.
* **FireRed/LeafGreen:** the rival character stands in for Blue: walking (the first 9 frames of `walk.png`; Blue doesn't run, bike or surf), Oak's intro (`intro.png`) and his three battle pics. Each pic has its own optional file, `rivalEarly.png`, `rivalLate.png` and `rivalChampion.png` (64x64), and falls back to the look's `front.png` when it's missing.

Your own character's art only replaces the gender you picked once there's a save, so with RIVAL off the Hoenn rival is always the game's own, battle pic included.

A boy or girl character only replaces that player unless GENDER is MY SAVE, so the menu ends with a reminder: **GENDER MY SAVE: FITS EITHER SAVE**. Enby characters replace either player. (The section names and the reminder can be selected but don't do anything; the game's mod options don't have rows the cursor skips.)

### The LENS screen
The same choices for the game you're playing are on a screen of their own: **LENS** on the START menu (above MODS, or EXIT), and **EMERALD LENS** on the OPTION menu, which also works from the Ruby/Sapphire/Emerald title screen. With [Facets](https://github.com/ElvieBlooms/facets) installed too, the two share one item instead: **PRISM**, on both menus, opens a short list (EMERALD LENS, with your character, and FACETS, with your NPC set), and picking one opens its screen; B there comes back to the list. Each mod has its own gem in the list (emerald for Emerald Lens, amethyst for Facets); the header takes the picked one's colour, and a faceted corner in the same colour shows what it's doing right now: your character, or a Pokémon and an NPC from Facets' sets. Each mod still works on its own. Up and down pick a row, left and right (or A) change it, and B closes it. Changes apply straight away, the same as in the mod options, and are saved to the same settings.

* **CHARACTER**, **LOOK**, **GENDER** (not for enby looks, which fit either save already), **RIVAL**, **RIVAL LOOK** (when a rival is set), **TEXT** and **SURF**, for the running family only, then **CREDITS**.
* **MIX** (press A on **LOOK**, or on **RIVAL LOOK** for the rival) wears one look with parts of others: a row for each kind of art, **WALK** (running too), **BIKE**, **SURF** (diving too, in R/S/E), **FISHING**, **FIELD MOVE**, **FLY**, **BATTLE**, **FRONT PIC**, **INTRO** (FR/LG), **MAP ICON** and **BAG**, each **AUTO** or any look this game offers, from any character. Seven rows show at a time; the list scrolls, with little arrows when there's more. The preview shows the row you're on: the bike on BIKE, the cast on FISHING, and so on, each from the look it'll come from. A look picked there is used first for that kind of art, even over the look's own, and anything it doesn't have falls back through the look as usual. So you can walk around as ASH and battle as KRIS, or give a character that only has walking sprites a back pic. The rival's MIX only has what the rival shows: in FR/LG, WALK, FRONT PIC (its battle pic) and INTRO (Oak's intro); in R/S/E, WALK, BIKE, SURF, FIELD MOVE and FRONT PIC. Each character keeps its own MIX, for you and for the rival, and LOOK shows a **+** while anything's mixed in. Mixed-in looks are credited on the CREDITS page. Only in the Gen 3 games for now. B goes back.
* A preview of the look: its `front.png` (FR/LG rivals: `rivalEarly.png`, else `front.png`) and a walking sprite from `walk.png`, found through the same fallback chain the game uses. The player rows show the player, the rival rows the rival.
* Under the rows: who the look replaces (with GENDER on MY SAVE, whoever your save picked), a red **Not shown** line when the save is the other gender (set GENDER to MY SAVE to fix it), what the rival stands in for (and, with TEXT on, what it's called), and as much of the look's `credit` as fits.
* **SURF** (only here in the Gen 3 games; in the Game Boy games it's in the mod options too) picks a Pokémon to ride while surfing, switched live: **BLASTOISE**, **DEWGONG**, **LAPRAS**, **LATIAS**, **LUDICOLO**, **MANTINE**, **PELIPPER**, **PIKACHU**, **TENTACRUEL**, **WAILMER** or **WHISCASH** (from `assets/surfmons`). It replaces the surf blob for everyone, whatever the look, and draws the Pokémon's front parts over the player's surf frames: the look's own `surf.png`, or the game's player when you have no look on. **OFF** (the default) keeps the look's surf blob, or the game's. Each family keeps its own. Fishing from the water and diving are left alone.
* **CREDITS** (press A) opens a page with every credit in full: your look, the rival's, the looks mixed into them, every other look offered for this game, and the mod's own. Up and down scroll, left and right turn a page, B goes back.

The mod options still have every row for both families.

### Text
With **TEXT** on (the default), lines that assume the player's or the rival's gender are reworded to match your characters:

* **The player:** the games already have both a boy and a girl version of most lines and use the one for the gender you picked, the same gender your character's art replaces. A girl or boy character keeps that. An enby character gets they/them wording whichever gender you picked. Lines the game says to everyone that assume a gender are reworded for the gender you picked too. With CHARACTER off, the player's lines stay the game's own.
* **The rival:** lines about the rival follow the RIVAL LOOK's `genderMode`. In FireRed/LeafGreen, Oak's intro introduces a girl rival as his granddaughter and an enby rival as his grandchild, Daisy calls them her sister or sibling, and Lance says she or they. With RIVAL off, the rival's lines stay the game's own.

FireRed/LeafGreen is covered: Oak's intro, Daisy and Lance on the rival; Mom, the Safari Zone warden, Bill, the S.S. Anne, Silph's president and a few others on the player (they/them wording for enby characters, where the game has a boy and a girl version); and bikers' "…, man" dropped for girls and enby. Ruby/Sapphire/Emerald needs much less, since the games already talk about May and Brendan as "my kid" and "our child": Brendan meeting an enby player who picked the girl, the Dewford Hall man's "chap", and the rival's mom, who says son, daughter or kid to match the RIVAL LOOK. In every game, an enby character also gets "Which would you like to be?" instead of "Are you a boy? Or are you a girl?" before the BOY/GIRL choice. Changes apply straight away (a message already on screen keeps its text). Each line is found by its own text, so it works the same in every version of a game, and a line another mod has changed, such as a translation, stays theirs.

Every folder of a character is still used as a fallback, in this order: the selected look, the character's other looks of the same `generation`, then its other looks (Gen 3 and Gen 4 looks before Game Boy ones, and the other way round for a Game Boy look, then the closest generation first, menu order within each), then the game's own sprite.

### Looks in the Game Boy games
In Red, Blue and Yellow (**R/B/Y** in the mod options) and Gold, Silver and Crystal (**G/S/C**), any look with `gen3` art can be your player too. Each has its own **CHARACTER** and **LOOK** rows, **RIVAL** and **RIVAL LOOK**, **SURF**, and G/S/C a **GENDER** row (Crystal has Kris; in the others there's only one player to replace). With Crystal Lens installed, these looks are picked on its **FRONT SPRITE** and **RIVAL LOOK** rows and LENS screen instead, and its **GENDER** row decides who they replace; its girl and enby text follow the look's `genderMode` from the next start. Only **SURF** stays in this mod's options. R/B/Y uses a look's `gen3/frlg` sheets first and G/S/C its `gen3/rse` ones, each falling back to the other family's, then to the character's other looks, sheet by sheet, then the game's own sprite. Game Boy looks are offered there too (the GBC looks, RED, the GAME BOY looks of GOLD, GARY and SILVER, and the rest), drawn from their own Crystal Lens files the same way as in the Gen 3 games, with their own front and back pics at Game Boy size. With Crystal Lens installed, a Game Boy look it already has itself (the KRIS ones copied from it) isn't listed twice.

* **Walking and biking** from `walk.png` and `bike.png`. The Game Boy games have one step per facing and mirror it every other step; Gen 3 art isn't symmetrical, so both of Gen 3's steps are used instead and nothing flips sides. 32-wide sheets work too.
* **Surfing**: the look's rider (`surf.png`) on the Pokémon from the **SURF** row (the same eleven as the LENS screen's) or the look's own `surfBlob.png`, with `surfOverlay.png` and `surfBlob.json` as in Gen 3. With neither, the game's own Seel or Lapras shows.
* **Fishing**: the fishing frame with the line out from `fishing.png`, which carries its own rod, so the Game Boy rod is left out.
* **Yellow's surfing Pikachu**: when Pikachu surfs, your character rides it, on Nolo33LP's surfing Pikachu (`assets/surfmons/pikachu`, also on the SURF row everywhere). A look with no `surf.png` in its chain leaves the game's own surfing Pikachu.
* **Battle pics**: the back pic's still frame from `back.png`, at its own size (the Game Boy games draw theirs twice the size), and `front.png` for the trainer card, Oak's intro, the Hall of Fame and the diploma.
* **Trainer card** in Gold/Silver/Crystal: the portrait box is 40x56, so it takes a Crystal Lens `trainerCardColor.png` or `trainerCard.png` from the look's folders if there is one, and otherwise the `front.png`, made smaller only if it doesn't fit.
* **The rival** (**RIVAL**, **OFF** by default): Blue in Red/Blue/Yellow, Silver in Gold/Silver/Crystal. Their battle pics come from `rivalEarly.png`, `rivalLate.png` and (Blue only) `rivalChampion.png`, each falling back to `front.png`, fitted into the 56x56 box when the drawing fits it; their walking sprite is the first frames of `walk.png`, one step each way like the game's other characters. The walking sprite changes on the next map, as the game sets up who's on a map when you enter it. The lines about the rival follow the RIVAL LOOK's `genderMode`, straight away: Oak's grandson becomes his granddaughter or grandchild, and he becomes she or they, in Oak's intro, Lance's speech and Gold/Silver/Crystal's lines about the thief, which also stop describing Silver's long red hair, whatever the look. With Crystal Lens installed, whichever mod draws the rival does this (the same `rival_text.lua` is in both).
* **The player's text**: with a girl or enby look, lines that call you boy, son, guy, sir or him say it the look's way: Mom's "All girls leave home some day", Bill's "Thanks, lady!", Lance at the Hall of Fame, Copycat in Crystal and the rest. These are Crystal Lens's girl and enby lines, so with Crystal Lens installed it does this itself, after a restart; on its own, Emerald Lens changes them straight away. A boy look keeps the game's own.
* Everything is full colour whatever palette mode you play in, the same as Gen 3.
* Changes apply straight away. **LENS** on the START menu (above MODS, or QUIT) and **EMERALD LENS** on the OPTION menu (with Facets installed too, the shared **PRISM** item, as in Gen 3) open a LENS screen drawn the Game Boy way: **CHAR**, **LOOK**, **GENDER** (Crystal only), **RIVAL**, **R.LOOK**, **SURF** and **CREDITS**, with a preview of the front pic and walking sprite. With Crystal Lens installed, its own LENS screen has these rows instead.

### Players from the other Gen 3 games
`"fromGame"` (optional, Emerald Lens only) in `meta.json` is `"red"`, `"leaf"`, `"brendan"` or `"may"`: the look is that player, read from your own copy of the other family's game through the engine's Union Room sprite loader, and it's offered in the family that player isn't from. **RED: FR/LG** and **LEAF: FR/LG** come from FireRed or LeafGreen and show in Ruby/Sapphire/Emerald; **BRENDAN: EMERALD** and **MAY: EMERALD** come from Emerald (or Ruby/Sapphire) and show in FireRed/LeafGreen. Nothing of theirs is shipped, so without that game imported the look falls back as usual. In Red/Blue/Yellow and Gold/Silver/Crystal all four are offered, each read from its own game, as the player or the rival: walking, biking and fishing (surfing too with a SURF Pokémon; otherwise the game's own Seel or Lapras shows). Their battle and trainer card pics come from the character's other looks, the same as in the Gen 3 games.

In FireRed/LeafGreen itself, **RED: FR/LG** and **LEAF: FR/LG** aren't offered (they're the game's own players), but RED's and LEAF's other looks still fall back to them, read from the game you're playing. So a LEAF look with only walking art bikes, surfs and fishes as FR/LG's Leaf, even on a save where you picked Red, instead of borrowing a Game Boy look's sheets.

* Walking and running, biking, surfing and fishing are laid out for the game you're playing: running frames reordered, 16-wide surf frames centred in the 32-wide ones (and the middle of R/S/E's kept in FR/LG's), FR/LG's bike used for both the Mach Bike (trick frames from its standing and pedalling frames) and the Acro Bike.
* Diving in Ruby/Sapphire/Emerald, for Red and Leaf: their surf frames in the dive shade (the same as the sprite tools' `dive --underwater`), made when the game loads them, on Elvie's Round dive blob, the only file these looks ship.
* Field moves: Red's and Leaf's own in R/S/E. The loader can't read R/S/E's five-frame field move, so in FR/LG Brendan and May use their standing frame for field moves, and their bike frame for the VS Seeker bike. Watering and decorating in R/S/E use Red's and Leaf's walking frames.
* Battle pics, the intro and the map icon can't be read from another game, so they fall back to the character's other looks: GREEN, BRENDAN and MAY have their own; RED, with only Game Boy looks, uses the game's.

These looks never become a character's default when it has art of its own, so adding them changes nothing you already picked. The LENS screen says **Read from your FR/LG game.** (or R/S/E) under one.

### Players from the DS games
`"fromDS"` (optional, Emerald Lens only) in `meta.json` is `"ethan"`, `"lyra"`, `"silver"`, `"lucas"`, `"dawn"`, `"barry"`, `"nate"`, `"rosa"`, `"hugh"`, `"hilbert"` or `"hilda"`: the look is that player or rival, read from your own HeartGold/SoulSilver, Diamond/Pearl/Platinum or Black 2/White 2 dump through [Prism Importer](https://github.com/ElvieBlooms/prism_importer), a separate mod. Install it, pick your dumps in its imports, then import them from **IMPORTER** in **PRISM**. Nothing of theirs is shipped, so a look only shows once its dump is imported (restart the game after importing one). Until then the LENS screen says **More looks with HG/SS.** (or D/P/Pt, B2W2, or Prism Importer when it isn't installed). If a dump goes missing later (after Prism Importer updates, say), your pick is kept: a DS character plays as the game's own player, a DS look falls back to the character's default look and a DS rival to the game's own, until the dump is imported again and the game restarts.

ETHAN, LYRA and SILVER also come straight from your own HeartGold or SoulSilver, and HILBERT and HILDA from your own Black or White, once that game is imported in gen1recomp itself, with no dump needed. That's their overworld sprites only (walking, the bike, surfing, and Ethan's and Lyra's fishing), so their battle pics still need the dump, and fall back to the character's other looks until then. The LENS screen then says **Read from your HG/SS game.** (or B/W).

These looks are offered in every game, as the player or the rival: **ETHAN**, **LYRA** and **SILVER: HG/SS DS** from HeartGold/SoulSilver, **LUCAS**, **DAWN** and **BARRY** (**D/P/PT**) from whichever of Diamond, Pearl or Platinum you imported, and **NATE**, **ROSA**, **HUGH**, **HILBERT** and **HILDA** (**B2W2**) from Black 2 or White 2. HILBERT, HILDA, NATE and ROSA also have a shipped **HGSS** look by DiegoWT, with Gen 3-size battle pics by Neon Skylar, so they're offered without a dump too.

* **Walking and running** come from the overworld sheets, standing on the game's feet rows. Silver, Barry and Hugh have no running frames, so they walk at running speed. Everyone but the rivals rides their own bike (the Acro Bike's tricks use the bike frames); the rivals fall back.
* **Surfing** uses the DS sitting frames, with the upright B2W2 ones for getting on and off. **Fishing** is the DS cast (the B2W2 line is cut where it runs past the frame). **Field moves** send out a Pokémon, from Lucas, Dawn and the B2W2 players' sheets; **diving** is the surfing frames in the dive shade. The rest (the HG/SS field move, watering, decorating, the rivals' surfing and fishing) uses the standing frames, so the right trainer always shows.
* **Battle pics** are the DS trainer pics cut to 64x64 around the trainer: feet on the bottom row when they fit, otherwise the head is kept. Backs keep the head and shoulders, and their throw follows the DS frames. B2W2's pics are its first animation frame, and its backs are big, so the head and shoulders fill the frame. Black 2/White 2 has no trainer pics of Hilbert and Hilda, so theirs come from the game.
* **Oak's intro** in FireRed/LeafGreen (`intro.png`) is the front pic at its full height; the trainer card uses the front pic too. The map icon falls back.

The LENS screen says **Read from your HG/SS dump.** (or D/P/Pt, B2W2) under one.

### Looks in the DS games
HeartGold, SoulSilver, Black and White show the same looks, with nothing new to draw: a look's `gen3` sheets are used as they are, since a Gen 3 walking frame is about the size of a DS one. HG/SS take FR/LG art first and B/W take R/S/E art first, then the other.

* The options have an **HG/SS** and a **B/W** section, each with **CHARACTER** (**OFF** to start with, so the game's own player stays until you pick one), **LOOK** and **GENDER** (the look's own, or **MY SAVE**). A boy or girl look only replaces that player, and an enby look both, as in the other games. Changes show straight away.
* The same kinds of looks as elsewhere are offered: drawn looks, Game Boy looks, the other Gen 3 games' players (**Players from the other Gen 3 games**) and the DS players and rivals (**Players from the DS games**). The game's own players aren't offered in their own game (Ethan and Lyra in HG/SS, Hilbert and Hilda in B/W), but their characters' other looks fall back to them.
* Covered: walking, running (HG/SS), the Bicycle, surfing, fishing, the field move pose (HG/SS), the battle back pic and throw, and the trainer card's portrait (the look's front pic, fitted into the box the game's own portrait fills).
* Drawn for the DS games: a look can have a `ds` folder beside `gen3`, with any of `walk.png`, `bike.png`, `surf.png`, `fishing.png`, `fieldMove.png`, `back.png` and `front.png` in the R/S/E sheets' frame order and frame counts (see **Sheet sizes**), at any frame size. Each one is used first, sheet by sheet, and anything it doesn't have comes from `gen3` and then the rest of the character's looks as usual.
* Not yet: running in B/W (it shows the walking steps), the Bag, the Pokégear and map icons, the Hall of Fame and the new-game intro. The B/W back pic is drawn at twice the Gen 3 size to match the DS pics; HG/SS's at its own size.
* The DS games only run mods on the newer modding API, so Emerald Lens now uses it everywhere (`"api": 3`). Nothing changes in the other games.

### Game Boy looks
A folder with no `gen3` folder for a game family, but with Crystal Lens's Game Boy art, is a Game Boy look there. Nothing is converted on disk, so the folder stays exactly as Crystal Lens reads it and can be copied back and forth. What it supplies:

* **Front pic** (`front.png`, and the FR/LG Oak intro) from `frontColor.png`, or `front.png` if there's no colour version. Gen 3 is always in colour, so the colour file comes first. It's drawn at its own size, centred, feet on the bottom edge: a 56x56 Game Boy pic sits in the 64x64 Gen 3 frame the way it does on a Game Boy.
* **Back pic** (`back.png`) from `backColor.png` or `back.png`, the same way. A taller pic, like Crystal Lens's full-body backs, keeps its top 64 rows (the game's log says so once). Game Boy backs have no throw, so every throw frame is the still pic.
* **Throw**: the folder's own `backThrow.png` (Emerald Lens only: 64x320, a Gen 3-size back pic standing, then four throw frames, in colour) is the back pic in the Gen 3 games instead, with its throw. Ruby/Sapphire/Emerald throw with frames 1, 2 and 4. The Game Boy games keep `backColor.png`.
* **See-through inside the trainer** is filled white, front and back, in every game, the way a Game Boy pic has no see-through at all. Some sheets (a Crystal Clear import, say) clear every white pixel, which let the battle scene show through a face or shirt. Only the see-through around the trainer stays clear; a back pic is cut off at the bottom, so its bottom edge isn't counted as outside. Your file isn't changed: the filled copy is made while you play.
* **Walking and biking** from the folder's own `overworldWalk.png` and `overworldBike.png` (Crystal Lens's 16x96 files, coloured with its `overworldColors`), or with `romOverworld` (below) from your own game. The six Game Boy frames are laid out on the Gen 3 sheets, at their own size, standing on the game's feet rows; steps mirror the way they do on a Game Boy. A look with a walking sprite but no bike sprite of its own (the GBC looks, say) rides anyway: the top of its own walking frames, down to row 10, on the bottom of the game's bike sprite (Kris's for a girl, Chris's otherwise, Red's without Gold, Silver or Crystal), all in the look's colours. That's read from your own game, so without one these looks keep the game's bike, and a look's own `overworldBike.png` always wins.
* **Full colour**: every overworld file here (walking, biking, surfing, the fishing poses and rod, the field move) can also come as a colour version, `overworldWalkColor.png`, `overworldBikeColor.png`, `overworldFishFrontColor.png` and so on (Emerald Lens only). It's used as it's drawn, with as many colours as you like and no `overworldColors`, the way `frontColor.png` is for the front pic. Keep the grey file next to it for Crystal Lens, which reads only that.
* **Surfing**: the folder's own `overworldSurf.png` (Emerald Lens only: 16x96, the six Game Boy frames like `overworldWalk.png`, of whatever shows while you surf, coloured the same way) for surfing and diving. Otherwise, with `romOverworld`, the Game Boy games show only the Pokémon you surf on, so that's what you get: Gen 1's Seel for Red and Blue, Gold/Silver/Crystal's Lapras for Gold, Kris and Silver. The Gen 3 surf blob under it is left out. In Ruby/Sapphire/Emerald, Red and Blue dive on Seel too, and Gold, Kris and Silver dive on Seel while surfing on Lapras (Seel comes from Red, Blue or Yellow; without one of those they dive on Lapras).
* **Fishing**: the Game Boy pose, the standing sprite's top half over a fishing bottom half, and the rod beside it. The bottom halves are Crystal Lens's `overworldFishFront.png`, `overworldFishBack.png` and `overworldFishSide.png` (16x8 each); the rod is `overworldFishRod.png` (Emerald Lens only: 8x16, the rod tile for facing down and up, then the one for facing left, placed as Gen 1 places its rod, or as Gen 2 places it with `"fishRod": "gen2"` in `meta.json`). Any of these the folder doesn't have comes from your own game, through the engine's `mod.datasets`: the `romOverworld` trainer's (Red and Blue from Red, Blue or Yellow; Gold, Kris and Silver from Gold/Silver/Crystal), or Red, Blue or Yellow's for any other look. A look with a walk but no way to complete the pose fishes with its other looks' art. Facing down, the rod hangs below the player's tile, as on the Game Boy.
* **Field moves and the VS Seeker**: the folder's own `overworldFieldMove.png` (Emerald Lens only: 16 wide, one to four 16x16 poses facing down, one under the next, coloured like `overworldWalk.png`). Using a field move plays the standing frame facing down, then the poses in order, holding the last. In FireRed/LeafGreen the VS Seeker raises the first and last poses, then swaps between them while it scans. Without the file, field moves fall back as usual.
* **Battle pics from your game**: a `romOverworld` look with no front or back files of its own takes them from your own game too, through `mod.datasets`, in the trainer's Gold/Silver/Crystal palette: Red's front from Gold, Silver or Crystal (Gen 1 has no battle pic of him) and his back from Red, Blue or Yellow (drawn twice the size, as Gen 1 does); Blue's three rival pics from Red, Blue or Yellow (or his Gym Leader pic from Gold/Silver/Crystal), which in FR/LG also stand in for the rival's three battle pics (`rivalEarly.png`, `rivalLate.png`, `rivalChampion.png`); Gold's front from Crystal and his back from Gold, Silver or Crystal; Silver's two rival pics from Gold, Silver or Crystal, which also stand in for `rivalEarly.png` and `rivalLate.png` (he has no back pic in any game, so that falls back as usual). Kris looks keep their own pics. The white around a pic is see-through.
* Everything else (the trainer card's other art and so on) falls back as usual: to the character's other looks, then the game's own sprite.
* **File names**: Crystal Lens's newer `meta.json` names each file instead of using the names above, and Emerald Lens reads those too. Each key takes `"dmg"` (the grey file) and `"fullColor"` (the colour one), or a plain name for just the grey file:

  ```json
  "frontSprite": { "dmg": "front.png", "fullColor": "frontColor.png" },
  "player": { "dmg": "crystalPlayer.png", "fullColor": "crystalPlayerColor.png" },
  "fishFront": "crystalFishFront.png"
  ```

  The keys are `frontSprite`, `backSprite`, `player` (walking), `bike`, `fishFront`, `fishBack`, `fishSide`, `card` (the trainer card) and `rivalEarly`, `rivalLate` and `rivalChampion`, plus Emerald Lens's own `surf`, `fieldMove`, `fishRod` and `backThrow` (one file, so either mode). A file `meta.json` doesn't name, or names but isn't in the folder, is looked for under its usual name, so older folders work as they are. Names stay inside the look's folder.

`romOverworld` (optional, Emerald Lens only; Crystal Lens ignores it) is `"red"`, `"blue"`, `"gold"`, `"kris"` or `"silver"`. It takes that trainer's Game Boy walking, biking and surfing sprites from your own installed copy of the game, through the engine's `mod.datasets` (the game's own sprite records): Red from Red, Blue or Yellow; Blue, the rival, from Red, Blue or Yellow (or Gold, Silver or Crystal, where he's the Viridian Gym Leader; Blue has no bike sprite); Gold from Gold, Silver or Crystal; Kris from Crystal; Silver, the rival, from Gold, Silver or Crystal (no bike sprite, so he rides on the bottom half of Chris's, like the GBC looks). Nothing is shipped, so if you haven't imported that game yet the look falls back as usual (the game's log says which game it needs). Gold/Silver/Crystal's sprites use their own colours; Gen 1's get Gen 2's (red for Red and Blue, blue for Seel). `overworldColors` overrides the trainer's colours, not the Pokémon's. A folder with only a `meta.json` and `romOverworld` is a look too: that's how **RED**, and the **GAME BOY** looks of **GOLD**, **GARY** and **SILVER**, work, battle pics included.

The sprite tools website makes Game Boy looks too: pick **Game Boy** as the look's generation in step 4, add the Crystal Lens files and, if you like, a game to take the sprites from. To draw them, or import them from another sheet, step 2 and 3 have a **Game Boy** family with its own sheet (`tools/sprite-templates/gb_sheet.png`): front, back, trainer card, walk, bike, surf, the three fishing halves and the rod.

Have a **Crystal Clear** player sheet (the standard one with Greyscale and Injecting palettes, then front, back, trainer card, walking, surfing, fishing and sword sprites)? "Add a Crystal Clear sheet" in step 4's Game Boy panel, or `tools/sprite-templates/crystal_clear.py`, cuts it into a Game Boy look: the pics greyscale and in the sheet's Injecting colours, the walking, surfing and fishing sprites, and its rod with `"fishRod": "gen2"`. The sword isn't used. The sheet's Injecting colours also become the look's `overworldColors`, so the walking, surfing and fishing sprites wear them too, in both mods (untick the box on the site, or use `--keep-colors`, to keep your own). Overworld art in plain greys keeps each grey's own shade, even when a sprite leaves one out.

A Game Boy look is never a character's default look when the character has Gen 3 or Gen 4 art, so adding one doesn't change what you already picked. The LENS screen says **Game Boy art.** under one.


Changing a character or look applies straight away, no restart needed: the player changes as soon as you're back in the game. The one exception is the FireRed/LeafGreen trainer card, which keeps the portrait it first loaded until the game restarts. Adding or editing files in a character folder still needs a restart.

Updating to 1.0.0, copy the new files over the old `emerald_lens` folder; no looks moved and your choices carry over. The new **R/B/Y** and **G/S/C** rows start **OFF**, so the Game Boy games don't change until you pick a look there. From 0.1.5 or earlier, your old character choice carries over to both Gen 3 families, wherever that character has art.

## Achievements
With [Recomp Achievements](https://github.com/ElvieBlooms/recomp_achievements) installed too, Emerald Lens adds 13 achievements of its own, on a **LENS** tab in its menu. They don't count on its main leaderboard (that's the RetroAchievements lists only), but they do on **Extra Credit**, as `emerald_lens`. They're saved in your game like the rest, so a new game starts them over. Without Recomp Achievements, nothing changes.

| Achievement | Points | How |
|---|---|---|
| Fresh Look | 2 | Play with a look on. |
| Behind the Lens | 1 | Open the LENS screen (this mod's, so not Crystal Lens's). |
| Wardrobe | 15 | Wear 10 different looks in one save. |
| Old School | 5 | Wear a Game Boy look in FireRed, LeafGreen, Ruby, Sapphire or Emerald. |
| New Tricks | 5 | Wear a Gen 3 or Gen 4 look in Red, Blue, Yellow, Gold, Silver or Crystal. |
| Across the Sea | 5 | Play as RED or LEAF in Hoenn, or as BRENDAN or MAY in Kanto. |
| Frenemies | 10 | Battle your rival while they wear a look. |
| Mirror Match | 15 | Battle a rival wearing the same character as you. |
| Surf's Up | 5 | Surf on a Pokémon from the SURF row. |
| Pika Pal | 10 | Ride the surfing Pikachu as your look (Yellow). |
| Sky High | 10 | Ride the Mt. Chimney cable car with a look on (Ruby, Sapphire, Emerald). |
| Hall of Lens | 25 | Enter the Hall of Fame wearing a look. |
| Long Walk | 10 | Walk 1,000 steps with a look on. |

## Sheet sizes
Every file is optional. Each one is looked for in the selected look's folder, then the character's other folders (in menu order), then the game's own sprite. A file that isn't exactly the right size is skipped and logged to the console, and the next folder is tried.

Each sheet is one vertical strip of frames, in the game's own order:

| File | FireRed/LeafGreen | Ruby/Sapphire/Emerald |
|---|---|---|
| `walk.png` | 16x32, 20 frames (16x640) | 16x32, 18 frames (16x576) |
| `bike.png` | 32x32, 9 frames (32x288) | 32x32, 9 frames (Mach Bike) |
| `acroBike.png` | -- | 32x32, 27 frames (32x864) |
| `surf.png` | 16x32, 12 frames (16x384) | 32x32, 12 frames (32x384) |
| `fieldMove.png` | 16x32, 9 frames (16x288) | 32x32, 5 frames (32x160) |
| `fishing.png` | 32x32, 12 frames (32x384) | 32x32, 12 frames (32x384) |
| `vsSeekerBike.png` | 32x32, 6 frames (32x192) | -- |
| `underwater.png` | -- | 32x32, 9 frames (32x288) |
| `watering.png` | -- | 32x32, 9 frames (32x288) |
| `decorating.png` | -- | 16x32, 1 frame (16x32) |
| `back.png` | 64x64, 5 frames (64x320): standing first, then the throw | 64x64, 4 frames (64x256): the throw first, standing **last** |
| `front.png` | 64x64 (also the trainer card) | 64x64 (also the trainer card and Birch intro) |
| `intro.png` | 64x96 (Oak intro) | -- |
| `mapIcon.png` | 16x16 (Town Map and Fly map) | 16x16 (region map, Fly, PokeNav and Pokedex area maps) |
| `flyBird.png` | 64x64, 2 frames (64x128): riding the bird as Fly takes off, then as it lands | -- (Hoenn draws the bird and player separately) |
| `rivalEarly.png`, `rivalLate.png`, `rivalChampion.png` | 64x64 each, only when the look is the rival (see The rival); each falls back to `front.png` | -- |

Gen 3 sprites are always full color.

In `walk.png`, draw the standing frames with the feet one row above the bottom and the steps a row lower, as the game does, or the walk won't bob like everyone else's (`pack_gen3.py feet` checks and fixes this, and where every other sheet's frames sit; see the tools README).

The 16-wide sheets (`walk.png`, `decorating.png`, and FRLG's `surf.png` and `fieldMove.png`) can also be drawn 32 wide, for characters bigger than the game's own, such as Gen 4 sprites. The game draws them centred on the tile with the feet on its bottom edge, so they just stand a little wider.

**Bigger frames.** Every overworld sheet except `underwater.png` can also have bigger frames, up to 64x64 with an even width, for a tall hat, a big mount or a long fishing rod. In `surf.png` that's how a Pokémon wider than the 32x32 `surfBlob.png` keeps its edges: they're drawn with the player, around the blob. Keep the same number of frames, just bigger; the frame size is worked out from the sheet. The game still draws each frame centred on the tile with the feet where its own frame has them, so the extra rows go on top. Rows that hang below the feet (a rod over the water) need a `frames.json` next to the sheet saying how many: `{ "fishing.png": { "below": 7 } }`. The same goes for Gen 1/2 for walking, biking, fishing and surfing. Any other size is still skipped. Reflections in water mirror the whole frame, so a rod hanging below shows a little in the reflection.

### Extras
Also optional, in the same folders and with the same fallback. They aren't the player, but the game only draws them for the player:

| File | FireRed/LeafGreen | Ruby/Sapphire/Emerald |
|---|---|---|
| `surfBlob.png` | 32x32, 6 frames (32x192): down, up, left, two bob frames each | 32x32, 3 frames (32x96): down, up, left |
| `bird.png` | 64x64 (the bird alone as it flies in and away; `flyBird.png` has the rider frames) | 32x32 (the bird the player rides) |
| `bag.png` | 64x64, 4 frames (64x256), one per pocket | 64x64, 6 frames (64x384), one per pocket |
| `diveBlob.png` | -- | 32x32, 3 frames (32x96): down, up, left |
| `surfOverlay.png` | 32x32, 3 frames (32x96): down, up, left | 32x32, 3 frames (32x96): down, up, left |

The games have no dive blob: their diver's Pokémon is drawn into the `underwater.png` frames. With a `diveBlob.png`, Emerald Lens puts it behind your underwater frames, where the surf blob goes, and it bobs along with the diver, so `underwater.png` can be the player alone (a free-floating diver, or surf-style sitting frames). It's only used with the `underwater.png` from its own folder, never borrowed by another look (whose divers may already carry their Pokémon) or put behind the game's own diver. Looks that share diver-alone art each need the `diveBlob.png` too. The sprite tools can make both from a look's surf art (see their README).

A `surfOverlay.png` is the part of the surf blob that goes in front of the player, like a Pokémon's head when you ride it, placed exactly like the blob. The game always draws the blob behind the player, so Emerald Lens draws the overlay into the player's own surf frames instead. A `surfBlob.json` next to the blob can move the player on it while surfing, `{"player": [[dx, dy], [dx, dy], [dx, dy]]}` for down, up and left (or one `[dx, dy]` for all), for a big Pokémon recentred in the blob's 32x32 (the surf frames grow to fit however far it moves). Both come only from the folder the surf blob came from, need the look's own `surf.png` somewhere in its chain, and show only while that blob does. The sprite tools make both from the surfing Pokémon sheets of the dynamic surf overworlds hacks, and have 32 ready-made ones (see their README and **Credits**).

The surf blob and bird have no boy or girl version, so they're only used when your character is the player in that save: a girl character's surf blob doesn't show for someone playing as the boy (enby, or GENDER on MY SAVE, works for either). The bag has one each, so it follows `genderMode` like the sprites.

## Sprite tools
`tools/sprite-templates` has blank templates in two formats you can use interchangeably: one combined sheet per game family, laid out like the standard community sheets, or one strip per game sheet. The extras have a smaller sheet of their own (`frlg_extras.png`, `rse_extras.png`). `pack_gen3.py` exports the game's own sprites from your imported cache to draw from, converts between the two formats, and packs your art into a look's `gen3` folder. `import_sheet.py` turns a sprite sheet made for something else (a fan game, a community collage) into our sheets. See its README. It needs Python 3 and Pillow, and isn't needed to play. The same tools also run as a web page in `tools/web`, with nothing to install: number a sheet's sprites, fill in the recipe by clicking them into the game's frames, build and pack it, watch it walk, run, surf and dive (and save that as a GIF to share), add ready-made surf and dive blobs, seat the look's rider on a ready-made Fly bird, combine partial sheets, and download a ready look folder. For now it runs on your own computer only: download `emerald_lens_tools-<version>.zip` from the [releases](https://github.com/ElvieBlooms/emerald_lens/releases) (the same files as `tools/` here; the mod zip doesn't include them) and double-click the launcher for your system (see `HOW TO TRY THE SPRITE TOOLS.txt`). A hosted version will follow once it's had some testing.

**Sheet Examples:**

**FR/LG**

<img width="500" height="378" alt="frlg_sheet" src="https://github.com/user-attachments/assets/a8ac5db8-e3b7-4a88-80cb-4164e082b5f8" /><img width="500" height="138" alt="frlg_extras" src="https://github.com/user-attachments/assets/d09a906e-c4a4-469e-a6ab-72c3653092c2" />

**R/S/E**

<img width="470" height="480" alt="rse_sheet" src="https://github.com/user-attachments/assets/d9d7a051-cd6e-4961-8dcd-4abde6fcd81a" /><img width="470" height="169" alt="rse_extras" src="https://github.com/user-attachments/assets/4decd6a4-f0e7-4d31-b0c0-cce6f22fdb3d" />

## Text tools
`tools/wording` checks the gendered text tables against your own install: it finds each line in your game's text cache, prints the reworded lines and measures them in pixels against the text box. It needs LuaJIT (and Python 3 for the pret helper), and isn't needed to play. See its README. The game's own text never goes in the repo; the tables only hold a hash of each line plus the new words.

## For other mods

A mod with its own lines, such as a cart's story text, can word them for the
chosen looks the way **TEXT** does for the game's. `mod.find("emerald_lens")`
gives `exports.textGenders()`, which returns `{ player = ..., rival = ... }`,
each `"girl"`, `"boy"` or `"enby"` (or nil where no look is chosen), and nil
with TEXT OFF or in a game Emerald Lens doesn't draw. Call it when the line is
shown rather than once at start, so it follows changes in the menu.

## Alongside other mods

* **Supervoxel69**: your look shows in its 3D view in every game it covers. In the Game Boy games the 3D view reads the player's sprite itself, so Emerald Lens puts the look on for the whole world draw, not just the player's. It picks the frames itself there, so every other step is the first one mirrored, the Game Boy way, rather than the Gen 3 art's own second step.
* **papermon** and **papermon battles**: nothing to set up. The paper figures and battle pics use the same sprites as the 2D game, so they show your look.

## Not covered yet
* New-game name choices.
* In link battles, an opponent who picked a replaced gender also shows your character, since front pics are replaced by picture number.
* Gold/Silver/Crystal's rival naming screen: with **RIVAL** on, its little icon is the top corner of the look's walking sheet.

## Credits
* Built on the Crystal Lens framework by Dgray66, used with permission. The gendered text follows Crystal Lens's girl and enby text modes, and in the Game Boy games uses its girl and enby lines.
* Gen 3 support: Elvie
* AANG: made by iamtrine, commissioned by Slawter666; front and back pics by waterpixelart
* ASH (ASH, BACK CAP, HATLESS): shared by kalarie on [PokeCommunity](https://www.pokecommunity.com/threads/looking-for-trainer-overworld-sprites-of-jesse-james.404892/post-9821260); original artist not named; HGSS (Gen 4 style) by PKMNTrainerRick
* BRENDAN: ORAS BRENDAN and SKATEBOARD from Team Aqua's Asset Repo; HGSS (Gen 4 style) by DiegoWT
* GARY (KANTO): by Alan_Flygon
* GOLD: R/S/E sprites from Team Aqua's Asset Repo, FR/LG sprites by FourLeafSunny; HGSS (Gen 4 style) by GregarLink10
* GREEN (BIG PUFF): sprites compiled from virdiangrass and Team Aqua's Asset Repo; additional edits and AcroJiggly by Elvie
* GREEN (GREEN): by LouLilie
* GREEN (HGSS, Gen 4 style): compiled by ChromeValiant; art by Poltergeist/Coffee Cup, Mid117, Wolfang62 and aethestode
* KRIS: R/S/E sprites by richardPT, FR/LG sprites by FourLeafSunny; KRIS BLUE edits by eykav
* KRIS: LOULILIE, PKATHLON and ROCKET (Gen 4 style) by LouLilie
* KRIS Game Boy looks, from [Crystal Lens](https://github.com/dburton95/crystal): ARALE by Amanda Arale-Chan, DARIO by DarioMelo, ROCKET A, ROCKET B and SYGNA (with their ZOOM backs) by Elvie
* RED, and the GAME BOY looks of GOLD, GARY and SILVER: read from your own games, nothing shipped
* RED and LEAF (FR/LG), BRENDAN and MAY (EMERALD): read from your own FireRed/LeafGreen or Emerald/Ruby/Sapphire, nothing shipped; Round dive blob by Elvie
* ETHAN, LYRA, SILVER (HG/SS DS), LUCAS, DAWN, BARRY, NATE, ROSA, HUGH, HILBERT and HILDA: read from your own DS dumps through Prism Importer, nothing shipped
* HILBERT, HILDA, NATE and ROSA: HGSS (Gen 4 style) by DiegoWT, front and back pics by Neon Skylar, Round dive blob by Elvie
* RED: RGBY by hyo, based on Poffin_Case's FR/LG-style overworlds; LIBERTY by tebited15, from LibertyTwins (Round dive blob by Elvie)
* LEAF: LIBERTY by tebited15, from LibertyTwins; Round dive blob by Elvie
* Crystal Clear (GBC) looks: LEAF (GBC and SYGNA) by Bani, BRENDAN (GBC) by Hyo, MAY (GBC) by isactuallyabear
* YELLOW (MANGA and MANGA NH, Game Boy looks of her manga design): by LilieBiehlina3siste; Yellow by Satoshi Tajiri and Hidenori Kusaka
* PEACH: GBC (Game Boy look, Crystal Clear) by Bani; HGSS (Gen 4 style) from Slawter666, Round dive blob by Elvie
* DAWN: GBC and CONTEST (Game Boy looks, Gold/Silver/Crystal style) by Trainerdx
* HARMONY (D/P and CONTEST, Gen 4 style): xlia_chanx's own character, art by xlia_chanx; Round dive blob by Elvie
* DAWN: HIKARI (Game Boy look, full colour, with a Gen 3-size throw) by BloodDll, edited from Trainerdx's GBC Dawn
* Surfing Pokémon on the LENS screen's SURF row (`assets/surfmons/`), from the dynamic surf overworlds hacks: Blastoise by eMMe97, Latias by Nolo33LP, Pikachu by Nolo33LP (additional editing by Jordank), Tentacruel by Avara, Wailmer by Hestia, Whiscash by EduarPokeN; Dewgong, Lapras, Ludicolo, Mantine and Pelipper are the hack's legacy sprites, edited from HG/SS sprites by its contributors (ghoulslash, grunt-lucas, Slawter666, Surskitty, wally-217)
* Surfing Pokémon in the sprite tools (`tools/sprite-templates/surfmons/`), custom drawn for the dynamic surf overworlds hacks ([expansion](https://github.com/jmynes/dynamic_surf_ows_masters-expansion) by Shiny miner, ansh and jordank; original by ghoulslash): Pokets: Barboach, Feebas, Lugia, Luvdisc, Masquerain, Relicanth, Sharpedo, Snorlax (4-frame snoring by Jordank), Surskit, Wailord, Zangoose; eMMe97: Blastoise, Squirtle; Michelle Soto: Carvanha, Dratini; Nolo33LP: Clamperl, Gorebyss, Huntail, Latias, Latios, Pichu (additional editing by Jordank), Pikachu (additional editing by Jordank), Raichu (additional editing by Jordank), Rayquaza; EduarPokeN: Corphish, Crawdaunt, Whiscash; Surskitty: Kyogre; Avara: Tentacool, Tentacruel, Wartortle; Hestia: Wailmer; and the hack's legacy Dewgong, Lapras, Ludicolo, Mantine and Pelipper, edited from HG/SS sprites by its contributors
* MAY: ORAS MAY and SKATEBOARD from Team Aqua's Asset Repo; HGSS (Gen 4 style) by DiegoWT
* SILVER: HGSS and ROCKET (Gen 4 style) by lichenprincess; SYGNA by KyleDove
