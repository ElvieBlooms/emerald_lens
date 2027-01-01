# Emerald Lens sprite templates

No terminal? `../web` runs these same scripts as a web page in your
browser (slice, a click-to-place recipe builder, animated previews, build,
pack, transfer, and a look folder download); see its README. To start it, double-click the
launcher for your system in `tools/`.

Looking for the gendered text? Its tools are in `../wording`, with their
own README.

For HeartGold, SoulSilver, Black and White, a look's `gen3` sheets are
used as they are. Sheets drawn for the DS games go in a `ds` folder beside
`gen3`, in the R/S/E frame order and counts, at any frame size (the mod
README's **Looks in the DS games**); pack them with the `rse` family and
move them over.

On a phone, or to keep looks through updates, zip the finished folders
and import the zip from the launcher instead of copying them in (the mod
README's **Importing looks from a zip**).

Have Game Boy art from Crystal Lens? It needs no packing: copy the folder
into `assets/sprites/` as it is and the mod fits its battle pics and
overworld files to the Gen 3 sizes when the game loads them (the mod
README's **Game Boy looks**); the website's step 4 makes one with its
**Game Boy** generation. To draw Game Boy art, or import it from another
sheet, use the `gb` family: `gb_sheet.png` (blank recipe
`recipes/blank_gb.json`) holds Crystal Lens's `frontColor` (56x56),
`backColor` (48x48), `trainerCardColor` (40x56), `overworldWalk` and
`overworldBike` (16x16, rows down, up, left; stand, then step), plus
`overworldSurf` (the same six frames, for surfing and diving), the three
`overworldFish*` bottom halves (16x8) and `overworldFishRod` (two 8x8 rod
tiles: down and up, then left). `overworldSurf` and `overworldFishRod` are
Emerald Lens's own; Crystal Lens ignores them. So is `overworldFieldMove`
(16 wide, one to four 16x16 poses facing down, played after the standing
frame for field moves and the VS Seeker); it isn't on `gb_sheet.png` yet,
so save it as its own file. Any of the overworld files can also have a
full-colour copy beside it (`overworldWalkColor.png` and so on), used as
drawn in Emerald Lens, and `backThrow.png` (64x320: standing, then four
throw frames) is a Gen 3-size back pic with its throw; neither is on the
sheet, and Crystal Lens ignores both. Packing `gb` writes the
files to the look folder's top level, where Crystal Lens keeps them:

    python3 pack_gen3.py pack gb gb_sheet.png ../../assets/sprites/mylook

It writes them under the usual names (`frontColor.png`, `overworldWalk.png`
and so on), which both mods read. A folder whose `meta.json` names its files
instead (Crystal Lens's newer `"player": { "dmg": ..., "fullColor": ... }`
keys) works in Emerald Lens too; see the mod README's **Game Boy looks**.

The overworld files are four shades, coloured by `overworldColors`. The
importer stands everything on its frame's bottom row and centres it, so a
rod tile drawn off-centre is easiest drawn straight on `gb_sheet.png` (or
moved with `shift`); the slicer skips pieces under 12 pixels, so a thin rod
won't get a number. `transfer gb` starts both Gen 3 sheets from Game Boy
art (front, back, walk, bike; surf goes to the surf frames). Use the Gen 3
families if you want proper Gen 3 sheets as well, in a `gen3/` folder next
to the Game Boy files.

Looks that are the other Gen 3 games' players (`"fromGame"`, the mod
README's **Players from the other Gen 3 games**) need no art at all: they're
read from the player's own games. Only a `diveBlob.png` goes in their
`gen3/rse` folder, from a `blobs/` set.

A **Crystal Clear** player sheet goes straight into a Game Boy look with
`crystal_clear.py`, no recipe needed:

    python3 crystal_clear.py sheet.png ../../assets/sprites/mylook

It finds the sprites by the sheet's blue (top-left) and green
(bottom-right) corner marks, so the sheet can sit anywhere on the image and
be scaled up by a whole number, and reads the Greyscale and Injecting
palette rows. It writes `front`, `back` and `trainerCard` in greyscale and
their `Color` versions in the Injecting colours (white touching the edge
becomes see-through), `overworldWalk`, `overworldSurf`, the three
`overworldFish*` halves (fishing tiles 1-6) and `overworldFishRod` (tiles 7
and 8; white is see-through in all the overworld art). The rod is drawn the
way Gen 2 places it, so the script adds `"fishRod": "gen2"` to `meta.json`,
and the Injecting row as `overworldColors`, so the overworld sprites wear
the sheet's colours too (`--keep-colors` leaves those out). It makes a
`meta.json` if the folder has none; `--no-meta` leaves it alone, and
`--meta-out keys.json` writes just the keys to their own file. If the folder
already has any of those files it stops; `--force` replaces them. The sword
is skipped.

Two formats, usable interchangeably -- draw in either, convert between them
at any point, and pack from either or both:

- **One combined sheet** (`frlg_sheet.png`, `rse_sheet.png`), laid out like
  the standard community sprite sheets: front, back and intro on top, then a
  labeled block per action. In every block the rows are facing **down, up,
  left** (right-facing frames are the left ones mirrored by the game).
- **Separate templates** in `frlg/` and `rse/`, one strip per game sheet, in
  the game's own frame order.

`frlg` is FireRed and LeafGreen; `rse` is Ruby, Sapphire and Emerald. Each
frame is boxed by a 1px magenta (#FF00FF) guide line; draw only inside the
boxes and keep the background transparent. Gen 3 sprites are always full color.

## Seeing the originals
Export the game's own sprites from your imported cache, in both formats by
default: a filled `frlg_sheet.png` / `rse_sheet.png` plus the separate
templates. Add `--sheet` or `--separate` for just one. They're Nintendo's art
from your own ROM, so keep them on your machine and out of any repo.

    python3 pack_gen3.py reference frlg girl /path/to/pokemon-love2d/firered ./ref-frlg
    python3 pack_gen3.py reference rse  girl /path/to/pokemon-love2d/emerald ./ref-rse
    python3 pack_gen3.py reference rse  girl /path/to/pokemon-love2d/ruby    ./ref-rse --sheet

Use `boy` instead of `girl` for a boy character.

## Converting between formats
`convert` turns a combined sheet into a folder of separate templates, or a
folder of separate templates into a combined sheet. Nothing is lost either
way, and anything not drawn yet stays blank.

    python3 pack_gen3.py convert frlg frlg_sheet.png ./frlg-separate
    python3 pack_gen3.py convert frlg ./frlg frlg_sheet.png

## Starting one game's sheet from the other

`transfer` copies a finished sheet into the other game's layout, so FRLG can
start from your RSE work (or the other way round):

    python3 pack_gen3.py transfer rse rse_sheet.png frlg frlg_sheet.png
    python3 pack_gen3.py transfer frlg_wide frlg_wide_sheet.png rse_wide rse_wide_sheet.png
    python3 pack_gen3.py transfer rse_extras rse_extras.png frlg_extras frlg_extras.png

- If the output sheet is already there, `transfer` stops rather than write
  over it; add `--force` to replace it.
- Every section with a counterpart moves over frame by frame: walk, run,
  fishing, surf, front, back, map icon, Mach Bike and bike, field move, and
  the surf blob and Fly bird on the extras sheet.
- The game draws every frame centred and standing on its bottom edge, so a
  frame moves centre to centre, bottom to bottom and lands where it was. A
  frame whose drawing doesn't fit the other game's frame (RSE's 32-wide
  field move into FRLG's 16) is left out; use a `_wide` family to keep it.
- Back pics move by what each frame shows, not by position: FRLG's
  standing frame (first) becomes RSE's (last) and the other way round, and
  the throw frames pair up wind-up to wind-up and thrown to thrown. Going to
  FRLG, RSE's one quick frame fills both of FRLG's.
- Anything with no counterpart stays blank: the Acro Bike, underwater,
  watering and decorating going to FRLG; the Oak intro, VS Seeker bike and
  walk extras going to RSE; one of FRLG's two quick back frames; the bag (same size,
  different picture). Draw those, or leave them for the fallback.
- The source can be a sheet or a templates folder, as with `pack`. The
  output is a combined sheet to check, finish and pack as usual.

## Combining partial work

`merge` puts several partial sheets together, frame by frame: say walking
on one sheet, biking on another, and the front pic in a templates folder.
Sources can be combined sheets, extras sheets, separate templates folders
or packed look folders, in any mix, and the result is one combined sheet
(an output ending in `.png`, plus the extras sheet beside it if any source
had extras) or a packed folder:

    python3 pack_gen3.py merge rse rse_sheet.png walk_work.png bike_work.png ./front-templates

- A frame drawn in only one source is taken from it, and frames no source
  drew stay blank.
- A frame drawn differently in two sources is a clash. The first source
  listed keeps it, and every clash is printed with the option to choose
  another: `--pick walk.png:4=2` takes frame 4 of `walk.png` from source 2
  (sources count from 1, frames from 0 like the game).
- `--report clashes.json` writes the clashes as JSON, and
  `--clash-frames DIR` saves each clashing version as a PNG to compare.
- A sheet of the other width is converted: 16-wide frames are centred in a
  `_wide` family, and 32-wide ones are read into a narrow family only if
  the drawing fits.

To add new art to a finished sheet, list the finished sheet first: the new
work fills its blank frames, and any frame you redrew shows up as a clash
to pick.

`pack --merge` packs into a look folder without losing what's already there.
The folder's own files are source 1 and the new work source 2, so the new
work fills blank frames and redrawn frames are clashes as above:

    python3 pack_gen3.py pack rse run_work.png ../../assets/sprites/<folder>/gen3/rse --merge
    python3 pack_gen3.py pack rse run_work.png ../../assets/sprites/<folder>/gen3/rse --merge --pick walk.png:9=2

Plain `pack` still replaces each file it writes, whole.

## Packing into the mod
Run these from this folder. Point `pack` at a combined sheet, a folder of separate templates, or a folder
holding both:

    python3 pack_gen3.py pack frlg frlg_sheet.png ../../assets/sprites/<folder>/gen3/frlg
    python3 pack_gen3.py pack rse  ./my-rse-work  ../../assets/sprites/<folder>/gen3/rse

When a folder has both, a drawn separate template is used over the same block
on the combined sheet (the script says so), and blank templates are ignored.
So you can keep most of a character on the sheet and redo one action as a
separate file, or the other way round.

Anything left blank is skipped, so a fallback folder or the game's own sprite
fills in. If a file is only partly drawn (say WALK but not RUN, which share
`walk.png`), it's still packed but you're told which frames are blank, since
the player would vanish in those poses. The script also warns if guide pixels
were painted over. Needs Pillow: `python3 -m pip install --user pillow`.

Need a fresh blank sheet? `python3 pack_gen3.py blank rse rse_sheet.png`

The look folder also needs a `meta.json` (label, character, genderMode, and
`"generation": 4` for DS-style art; see the mod README). If the art is
someone else's, add their name under `"credit"` so it travels with the folder.
A look that only covers part of the set (walking sprites and an intro, say)
can name where the rest comes from with `"borrow"`, a character or a look's
folder for everything (`"default"`) or for one kind of art (`"walk"`, `"bike"`,
`"surf"`, `"fishing"`, `"fieldMove"`, `"fly"`, `"battle"`, `"front"`, `"intro"`,
`"mapIcon"`, `"bag"`, or `"overworld"` for the first six); see the mod README.
Players can also mix looks themselves on the LENS screen (A on LOOK).
The in-game **LENS** screen shows `credit` under the look (and in full on its
CREDITS page),
along with its `front.png` and a walking preview from `walk.png`, so it's a
quick way to check a new look in game.

## Frame sizes

| Game sheet | FireRed/LeafGreen | Ruby/Sapphire/Emerald | Combined sheet block(s) |
|---|---|---|---|
| walk.png | 16x32 x 20 | 16x32 x 18 | WALK, RUN (+ WALK EXTRA on FRLG) |
| bike.png | 32x32 x 9 | 32x32 x 9 | BIKE / MACH BIKE |
| acroBike.png | -- | 32x32 x 27 | ACRO BIKE |
| surf.png | 16x32 x 12 | 32x32 x 12 | SURF (sit, move, jump) |
| fieldMove.png | 16x32 x 9 | 32x32 x 5 | FIELD MOVE (/ VS SEEKER) |
| fishing.png | 32x32 x 12 | 32x32 x 12 | FISH |
| vsSeekerBike.png | 32x32 x 6 | -- | VS SEEKER BIKE |
| underwater.png | -- | 32x32 x 9 | UNDERWATER |
| watering.png | -- | 32x32 x 9 | WATERING |
| decorating.png | -- | 16x32 x 1 | DECORATE |
| back.png | 64x64 x 5 | 64x64 x 4 | BACK: FRLG stands in the first frame, then throws (wind-up, two quick frames, thrown); RSE throws first (wind-up, quick frame, thrown) and stands in the LAST frame |
| front.png | 64x64 | 64x64 | FRONT (also the trainer card, and the RSE intro) |
| intro.png | 64x96 | -- | INTRO (FRLG's Oak intro) |
| mapIcon.png | 16x16 | 16x16 | MAP ICON (Town Map / Fly map marker; also the PokeNav and Pokedex area maps on RSE) |
| flyBird.png | 64x64 x 2 | -- | FLY (OFF / IN): the player on the bird as Fly takes off, then lands. Draw the bird too; the reference shows where it sits |

A look used as the FR/LG rival (Blue) can also have `rivalEarly.png`,
`rivalLate.png` and `rivalChampion.png` (64x64 each) for his three battle
pics; each falls back to `front.png`. They aren't on the templates: draw
them like `front.png` and put them in the look's `gen3/frlg/` folder. The
R/S/E rival uses the look's ordinary sheets (see the mod README).

The FRLG sheet grew a FLY block at the bottom. A sheet made before it still packs:
the missing block is read as blank and you're told so.

## Extras (optional)

The surf blob, the Fly bird, the bag and the dive blob have their own smaller sheet,
`frlg_extras.png` / `rse_extras.png`, with separate templates in
`frlg_extras/` and `rse_extras/`. Every command takes `frlg_extras` or
`rse_extras` in place of `frlg` or `rse`:

    python3 pack_gen3.py reference frlg_extras girl /path/to/pokemon-love2d/firered ./ref-frlg
    python3 pack_gen3.py reference rse_extras  girl /path/to/pokemon-love2d/emerald ./ref-rse
    python3 pack_gen3.py convert   rse_extras  rse_extras.png ./rse-extras-separate

Packing goes to the same `gen3/frlg` or `gen3/rse` folder as everything else.
`pack frlg` with an extras sheet packs it as extras, and packing a folder that
holds both the main work and the extras packs both:

    python3 pack_gen3.py pack frlg frlg_extras.png ../../assets/sprites/<folder>/gen3/frlg
    python3 pack_gen3.py pack rse  ./my-rse-work   ../../assets/sprites/<folder>/gen3/rse

| Game sheet | FireRed/LeafGreen | Ruby/Sapphire/Emerald | Extras sheet block |
|---|---|---|---|
| surfBlob.png | 32x32 x 6 | 32x32 x 3 | SURF BLOB (rows down, up, left; FRLG has two bob frames each) |
| bird.png | 64x64 | 32x32 | FLY BIRD (FRLG: the bird alone, before and after the rider frames in `flyBird.png`) |
| bag.png | 64x64 x 4 | 64x64 x 6 | BAG (one per pocket; frame 0 also shows while the bag opens) |
| diveBlob.png | -- | 32x32 x 3 | DIVE BLOB (rows down, up, left; drawn behind the underwater frames) |

The DIVE BLOB block was added after the first release, in space that was
background on older `rse_extras.png` sheets; on those it's read as blank and
you're told so. `reference` has no game art for it: the games' diver has its
Pokemon drawn into the underwater frames, and the mod draws a dive blob
where the surf blob goes (blob at (-8, -8) from the tile, as above). It's
only drawn behind the `underwater.png` in the same folder; other looks of
the character don't borrow it.

### Ready-made surf and dive blobs

`blobs/` has four sets of plain mounts for looks with no blob of their own
(Round, Ray, Finned and Flippers, drawn by Elvie). Each set has the FR/LG
`surfBlob.png` (six frames: the bob swaps between two per facing), the
R/S/E `surfBlob.png` and a matching `diveBlob.png`. `blobs` copies a set
into a packed look's `gen3` folder, for whichever families it has:

    python3 pack_gen3.py blobs ../../assets/sprites/<folder>/gen3 blobs/set1
    python3 pack_gen3.py blobs ../../assets/sprites/<folder>/gen3 blobs/set2 --dive

- `--surf` or `--dive` copies just those; files already there are kept
  unless you add `--force`.
- The dive blob only shows behind `underwater.png` from the same folder
  (see Dive blob above), so a look with no diving art of its own also needs
  `dive --underwater`.

### A surfing Pokémon as the surf blob

The dynamic surf overworlds hacks (ghoulslash's FireRed hack and its
expansion by Shiny miner, ansh and jordank) draw a Pokémon to surf on: the
Pokémon facing down, up and left, two bob frames each, then the same again
with just the parts that go in front of the player. `surfmon` turns one into
the look's surf blobs plus `surfOverlay.png`, which the mod draws over the
player:

    python3 pack_gen3.py surfmon surfmons/lapras.png ../../assets/sprites/<folder>/gen3

- `surfmons/` has 37 ready-made sheets: the 32 custom drawn for the
  expansion, free to use with credit, and five of the hack's legacy ones
  (Dewgong, Lapras, Ludicolo, Mantine, Pelipper), edited from HG/SS
  sprites by its contributors and credited that way. Eleven of them also ship
  with the mod in `assets/surfmons/<id>/frlg|rse`, built with this command,
  for the LENS screen's SURF row; a new one there needs its folder and a
  `meta.json` with `label` and `credit`. `surfmons/kits.json` lists each one's
  artist: put it in the look's `credit` (the website does that for you).
- The FR/LG blob takes both bob frames, the R/S/E one the first (it bobs in
  code); the overlay is the first frame's front parts, for both families.
  The blob includes the front parts too, so nothing's missing where the
  player doesn't cover it.
- All the hack's layouts work: 12 frames (the usual), 6 (no front parts),
  16 (its own right-facing frames, not used: the games mirror left) and 32
  (four frames a facing; the first two are used).
- 64x64 sheets: the games' blob is 32x32, so each facing keeps the 32x32
  centred on its drawing (as little as possible is cut, at full size), and
  the rider moves with it to stay where the sheet drew them. Those rider
  offsets go in `surfBlob.json` next to the blob, `{"player": [[dx, dy],
  [dx, dy], [dx, dy]]}` for down, up and left (right mirrors left), and the
  mod moves the player by them while surfing on that blob. Any distance
  works: past the edge of the 32x32 surf frame (8 px either way, 12 up or
  2 down) the mod makes the player's surf frames bigger to fit, the way it
  does for fishing's rod.
- `--off dx,dy` sets the offset for every facing yourself, or
  `--off dx,dy/dx,dy/dx,dy` one each (any sheet, 32x32 ones too).
  `--middle` keeps the middle 32x32 instead of centring (where the hack's
  template seats the rider, so no offset), and `--half` draws the whole
  frame at half size (every edge kept, but the Pokémon smaller than the
  rider).
- Colour 0 of an indexed sheet is see-through (those sheets fill it with a
  backdrop colour, and some say otherwise in the PNG).
- Files already there are kept unless `--force`.

### Fly bird from a ready-made bird

`flybird` makes a FR/LG look's `flyBird.png` from a bird kit and the look's
own `surf.png`: the kit's back layer (whatever sits behind the rider, like
the far wing), the surf sitting frame tilted 10.23 degrees clockwise on top
of it, then the kit's front layer (the bird itself and its near wing) over
the rider. The rider is turned pixel for pixel (nearest neighbour), so it
keeps its colours.

    python3 pack_gen3.py flybird ../../assets/sprites/<folder>/gen3/frlg flybirds/pidgeot
    python3 pack_gen3.py flybird ../../assets/sprites/<folder>/gen3/frlg flybirds/pidgeot --off 1,-2 --in 0,1

- `--off x,y` and `--in x,y` nudge the rider in the fly-off and fly-in
  frames (+ is right and down). Riders are drawn at different sizes, so
  most looks need a pixel or two.
- `--off-tilt` and `--in-tilt` set a frame's tilt in degrees clockwise,
  for a bird that holds its rider at another angle. A kit can set it too:
  `"tilt"` on the kit, or on a single frame.
- `--out` writes somewhere else; an existing `flyBird.png` is kept unless
  you add `--force`.
- A kit is a folder in `flybirds/`: `back.png` and `front.png` (64x128,
  fly-off on top, fly-in below) and `kit.json` with the tilt and, for each
  frame, the surf frame that rides (0 down, 1 up, 2 left), whether it's
  mirrored, and where the tilted rider's centre goes (`x`, `y`).
- A kit can also have `bird.png` (64x64): the bird alone, the FR/LG extra
  the game shows flying past. `flybird` writes it into the look as well, so
  the bird matches; `--no-bird` leaves it out.
- `flybirds/pidgeot` and `flybirds/fearow` are drawn by Elvie.

### Underwater art from surf art

Most sets drawn for other games (Gen 4 ones especially) have no diving
sprites. `dive` makes a start from a packed R/S/E look folder's surf art:

    python3 pack_gen3.py dive ../../assets/sprites/<folder>/gen3/rse
    python3 pack_gen3.py dive ../../assets/sprites/<folder>/gen3/rse --blob

- `--blob` makes `diveBlob.png` from `surfBlob.png`, recolored into four
  dark blues by brightness, like the games' diver.
- `--underwater` fills `underwater.png` with the `surf.png` sitting frame
  for each facing (the game draws underwater frames in the same place as
  surf ones), with a navy wash so the diver looks underwater: navy
  (#001971) laid over the sprite at 60%. `--no-shade` keeps the surf
  colours.
- `--from-walk` takes the `walk.png` standing frames instead, for surf art
  drawn with the Pokémon in (fan games), where the sitting frame would
  bring bits of the Pokémon along. Pair it with a ready-made dive blob
  (`blobs ... --dive`).
- With neither, it does both. A file that's already there is kept unless
  you add `--force`.

A recipe can fill the `dive blob` section too, like `surf blob`.

### Hopping on and off (surfjump)

The game uses `surf.png` frames 9-11 (facing down, up, left) while the
player hops on and off. Surf art drawn with the Pokémon in has no hopping
pose, so the folder importer fills them with the sitting frame, Pokémon
and all. `surfjump` puts the `walk.png` standing frames there instead,
feet lined up, in whatever frame size `surf.png` has:

    python3 pack_gen3.py surfjump rse ../../assets/sprites/<folder>/gen3/rse

`--run` takes the first running frame for each facing instead, with both
legs out (R/S/E frames 9-11, FR/LG 9, 12 and 15); `dive --from-walk --run`
does the same for the diver. Run either after `feet --match`, so it takes
the matched frames.

## Where frames sit (feet)

The game's walking frames bob: in a standing frame the feet are a row above
the bottom, and in the steps the whole sprite drops a row (FRLG keeps its
left-facing steps up). R/S/E's running frames (`walk.png` 9-17) have rows of
their own. Art drawn with every frame on the bottom row walks without the
bob, and next to sets that have it, it looks a pixel off. Frame by frame,
the game's lowest rows are:

| walk.png | Stand (down, up, left) | Steps down | Steps up | Steps left |
|---|---|---|---|---|
| FRLG | 30, 30, 30 | 31, 31 | 31, 31 | 30, 30 |
| RSE walking | 30, 30, 30 | 31, 31 | 31, 31 | 31, 31 |
| RSE running (9-17) | 29, 29, 30 | 30, 30 | 31, 31 | 31, 31 |

FRLG's running frames (`walk.png` 9-17) and walk extras (18-19) have rows
of their own too. The other sheets follow the game the same way:

- Bikes (`bike.png`, `vsSeekerBike.png`, the Acro Bike's riding frames) sit
  on the bottom row; the Acro Bike's wheelie and hop frames lift to rows
  28-30, as in the game.
- Surfing: FRLG's sit on row 29; RSE's frames vary between 29 and 31.
- `fieldMove.png`, `decorating.png` and most of `watering.png`: row 30.
- `back.png` reaches the bottom edge (row 63) in every frame; `front.png`
  stops a row above it (62).
- Fishing and underwater aren't checked: the rod and the diver's mount make
  the lowest row the art's own business.

(All measured from pret's pokeemerald and pokefirered through their pic
tables, so frame N of the game's art is frame N of our sheet. Where the
boy's and girl's art differ, either row is accepted.)

In the game's walk the head is what drops: in every step it's exactly one
row below the standing frame's, in the same column, in all facings of both
games (FRLG's left steps keep their feet up, but the head still drops). So
`feet` lines walking steps up by the head: one row below their standing
frame's, and not shifted sideways. If the steps are drawn taller than the
standing frame (most HGSS sets) and there's no room below to drop them, the
standing frame goes up to a row above the game's to make room. If even that
doesn't fit, the feet decide and the set keeps its own bob (HGSS down and up
steps, drawn 2 rows taller, rise a row instead of dipping).

Running works the same way against its own standing frame (`walk.png` 9, 10
and 11 on R/S/E; 9, 12 and 15 on FR/LG): the game's running steps are a row
below it too.

`feet` checks a packed look folder against these, and `--match` moves each
frame up or down onto the game's row. Only whole frames move; the art is
untouched. A frame that's a copy of an earlier one (tricks drawn as the
riding frame, say) stands in for art the set doesn't have, so it moves with
its original rather than to the game's row for that trick. A sheet with a
frame too tall to move up without losing its top row is left as it is
(moving the rest would leave a trick half lifted):

    python3 pack_gen3.py feet rse ../../assets/sprites/<folder>/gen3/rse
    python3 pack_gen3.py feet rse ../../assets/sprites/<folder>/gen3/rse --match

`import_sheet.py build` puts sprites on these rows too, except that a sprite
used for several frames of a sheet goes on its first frame's row.
Strip frames and Essentials grids keep the set's own placement; run `feet
--match` on the packed folder if you want those on the game's rows.

## Surf placement (reference only)

`frlg_surf_placement.png` and `rse_surf_placement.png` show how the game lines
up the player and the surf blob, one cell per facing (right is left mirrored):
pink is the player's frame, blue the blob's, and the dots mark the tile the
player stands on. They aren't packed; they're for checking placement.

From the tile's top-left corner, the 32x32 blob is drawn at (-8, -8), behind
the player. The player is centred on the tile with its feet on the tile's
bottom edge: (0, -16) for FRLG's 16x32 frames, (-8, -16) for RSE's 32x32. So
the player's bottom 24 rows sit over the blob's top 24, and the blob's last
8 rows show below the feet. Standing still, both bob up 1px together (FRLG
also swaps to the blob's second frame), so the overlap never changes.

| Facing | Player frame (surf.png) | Blob frame (surfBlob.png) FRLG | RSE |
|---|---|---|---|
| Down | 0 | 0, 1 | 0 |
| Up | 1 | 2, 3 | 1 |
| Left | 2 | 4, 5 | 2 |
| Right | 2, mirrored | 4, 5, mirrored | 2, mirrored |

`surf` draws the same layout with real art, from a look's folder and/or the
game's own sprites:

    python3 pack_gen3.py surf frlg girl my_surf.png --art ../../assets/sprites/<folder>/gen3/frlg --game /path/to/pokemon-love2d/firered

## Importing a sheet made for something else

`import_sheet.py` turns a sprite sheet from a fan game or a community collage
into our combined sheets, ready to check, touch up and pack. Nothing is
resized: sprites are cut out at their real size and set into our frames.

1. **Number the sprites.** `slice` removes the background (transparent, or a
   flat backdrop colour), shrinks a sheet that was blown up 2x/3x/4x back to
   its real size, and writes a preview with every sprite boxed and numbered:

        python3 import_sheet.py slice their_sheet.png numbers.png

2. **Write a recipe** saying which numbers go where. Keys are our sheet's
   section names in lower case (`walk`, `run`, `bike` / `mach bike`,
   `acro bike`, `fish`, `surf`, `underwater`, `watering`, `field move`,
   `back`, `front`, `surf blob`, `fly bird`, `bag`, ...), each with the
   frames per facing (`down`, `up`, `left`) in our order, or `frames` for
   one-row sections. Right-facing rows on the source are skipped, since the
   game mirrors left.

        {
          "family": "rse",
          "sections": {
            "walk": { "down": [59, 60, 62], "up": [96, 97, 99], "left": [63, 64, 66] },
            "surf with blob": { "down": [5, 6, 8, 5], "up": [47, 48, 50, 47], "left": [21, 22, 24, 21] }
          }
        }

   - Sections with facings need them named (`"walk": {"down": [...],
     "up": [...], "left": [...]}`); one-row sections (`front`, `back`,
     `field move`...) can be a plain list (`"back": [12, 13, 14, 15]`).
   - An entry can be a number, a list of numbers drawn as one sprite (a
     sprite that came out in two bits), `{"piece": 12, "flip": true}`, or
     `null` to leave a frame blank.
   - A fishing rod (or anything else) reaching below the feet would lift the
     sprite, since the lowest pixel goes on the foot row (the game's row
     for that frame; see Where frames sit). `{"piece": 40,
     "hang": 5}` says 5 pixels hang below the feet: the feet stay put and
     whatever doesn't fit the frame is cut off.
   - `"shift": -3` moves a sprite 3 pixels left of centre (positive is
     right), to choose which side loses pixels when it's wider than the
     frame: keep the pointing hand, lose the edge of the bag.
   - Sprites drawn touching each other come out as one piece. `"split":
     {"29": 4}` cuts piece 29 into 4 columns (`[4, 2]` for columns and rows),
     used as `"29.1"`, `"29.2"`...
   - `"surf with blob"` takes surf sprites drawn together with the mount, as
     most fan games do (frames per facing: sit, step, step, jump). Each is cut
     in two using the game's own placement (see Surf placement): what falls in
     the player's frame goes to surf.png, the rest to surfBlob.png. In game it
     looks the same as the original, except while hopping on or off the
     water, when the game draws the blob by itself for a moment.
   - Optional: `"scale"` and `"background"` (`"#ff7f27"`) if the guesses are
     wrong (`"background": "none"` clears no colour at all, only pixels
     already transparent count, for sheets whose backdrop colour also shows
     up in the sprites), and `"reach"` (default 1) for how far apart pixels can be and
     still count as one sprite. Keep the same values for `slice` and `build`
     (`--scale`, `--bg`, `--reach`) so the numbers match.
   - Sheets saved as JPEG or WebP (Discord and many image hosts convert
     them) come with thousands of smeared colours and a speckled halo round
     every sprite. These are spotted and cleaned up on their own: the halo
     goes with the backdrop and the colours are snapped back to a palette of
     48. Small light patches inside a sprite, like eye whites, are kept.
     `"lossy": false` / `true` (`--lossy no` / `yes`) overrides the guess,
     and `"colors"` (`--colors`) changes the palette size. An original PNG
     still gives the best result when you can get one.

   `recipes/blank_frlg.json` and `recipes/blank_rse.json` list every
   section for each game with the right number of frames (all `null`) and
   a note on what each one is; copy one, fill in your numbers and delete
   what you don't need.

   `recipes/` also has worked examples:
   - `example_essentials_rikku.json`: a Pokemon Essentials layout (4x4 per
     action: rows down, left, right, up; columns stand, step, stand, step).
   - `example_frlg_jigglypuff.json`: a FRLG-style collage with a Jigglypuff
     surf mount.
   - `example_kris_artist_frlg.json` / `_rse.json`: the layout used by the
     artist of one of our Kris sets (rows down, left, right, up; a 16-frame
     row per facing that comes out as one piece and is split; bike and
     fishing grids of 8 columns; back frames along the top).
   - `example_dp_dawn_rse.json` / `_frlg.json`: a Diamond/Pearl trainer rip
     (labelled boxes on white, rows down, right, up, left) on the wide
     sheets, with the big back pics, portrait and intro shrunk to fit.
   - `example_kris_hgss_collage_rse.json` / `_frlg.json`: an HGSS-style
     Kris collage (rows down, left, up, right; step, stand, step), a WebP on
     the wide sheets, with the battle throw strip pasted under the sheet and
     `hang` on the rod frames. `example_kris_rocket_collage_*.json` takes
     the black Rocket uniform walk and run from the same sheet.

3. **Build** from the original sheet (not the numbers preview, which has
   the boxes and labels drawn on it), then look over the result and pack it
   as usual:

        python3 import_sheet.py build their_sheet.png recipe.json ./imported
        python3 pack_gen3.py pack rse ./imported ../../assets/sprites/<folder>/gen3/rse

   Each sprite is centred, with its lowest pixel where the game's own art
   stands. It warns about anything too big for its frame (cut off, never
   shrunk). Whatever the source doesn't have stays blank, so the game's own
   sprite fills in. If a section is only partly mapped, `pack` warns about
   the blank frames, since the player would vanish in those poses.

### A folder with one file per action

Sets made for Pokemon Essentials (and fan games built on it) usually come as
a folder of charsets, one image per action, each a grid with a row per
facing. Point `build` at the folder; the recipe names the file for each
section instead of numbering sprites:

    {
      "family": "rse_wide",
      "layout": "essentials",
      "files": {
        "walk": "trProtagGirl_Walk.png",
        "run": "trProtagGirl_Run.png",
        "mach bike": "trProtagGirl_Bike.png",
        "surf": "trProtagGirl_Surf.png",
        "fish": "trProtagGirl_Fish_offset.png",
        "field move": "trProtagGirl_UseHM.png"
      }
    }

    python3 import_sheet.py build ./their-folder recipe.json ./imported

- `"essentials"` is a 4x4 grid, rows down, left, right, up. Grid cells can be
  any size (fishing sheets often use bigger ones); blown-up files are shrunk
  back first.
- Frames are picked for you: stand, step, step for walking, running and
  biking; all four for fishing; sit, step, step, sit for surfing; a one-row
  file (field move) counts through and holds its last frame. Extra frames
  (Acro Bike tricks, VS Seeker) repeat the standing frame. To choose your
  own, give the file as `{"file": "...", "columns": [0, 1, 3]}` (or
  `"columns": {"down": [...], "up": [...], "left": [...]}`); `"grid": [4, 4]`
  and `"rows": [...]` change the layout for one file.
- Cells are placed as drawn, not trimmed, so bobs and rods stay where the
  artist put them: the row the feet stand on lines up with ours.
- Essentials surf sprites don't include the blob, so the game's own blob
  (or your `surfBlob.png`) is used.
- Sets that draw the Pokémon in with the player (Pokémon SDK games do) take
  `"surf": {"file": "...", "mount": true}`. Each cell is set in the game's
  surf layout with the mount's lowest row on the blob's, then split: the
  player's frame goes to surf.png, the rest to surfBlob.png, like a collage's
  surf sprite (see surf placement). In game it looks the same as the
  original, except for the moment you hop on or off.

Pokémon SDK games keep their graphics packed in `pokemonsdk/master/`
(`character` for overworld sheets, `battler` for battle sprites). Their
hero sheets are the same 4x4 grid once unpacked;
`recipes/example_psdk_folder_rse.json` / `_frlg.json` are worked examples
(Aethestode's Yellow).

`recipes/example_essentials_folder_rse.json` / `_frlg.json` are worked
examples.

### A folder of loose images (a character compilation)

A folder holding a character's sprites as separate files (strips in the
decomp's own format like `walking.png` or `mach_bike.png`, a back pic,
maybe a collage) can be numbered as one sheet. Slice the folder:

    python3 import_sheet.py slice ./Green green_numbers.png

- Strips are found by their size (frames side by side up to 96 tall, or
  square frames stacked) and cut into frames. Each frame keeps its place in
  its cell, since that art is already lined up, and is set on our frame's
  bottom edge. Anything else (a collage) is cut into pieces as usual.
- Numbers run across the whole folder, files in name order; the preview
  labels each file with its range. A strip frame can also be named
  `"file:frame"` (`"walking:3"`, frames counted from 0 like the game), which
  keeps working if you add files later, while plain numbers shift.
- Write a normal recipe (`sections`, as for a sheet) and build with the
  folder. The same folder can feed a recipe for each game:

      python3 import_sheet.py build ./Green green_frlg.json ./out-frlg

- A 32-tall strip can be 16-wide frames (walking) or 32-wide ones (biking).
  Sprites that fill 16-wide frames touch at every edge, so the guess goes
  by how much each line is crossed: a sprite's middle on the half-way
  lines means 32-wide frames, a pixel or two at every line means 16.
- `"cells": {"odd.png": [32, 32]}` sets a file's frame size if the guess is
  wrong; `"cells": {"collage.png": "pieces"}` cuts it into pieces instead.
  A strip frame can also be cut (`"split": {"12": 2}`); the parts stay
  frames, each kept where it is in its half of the cell.
- A big folder (a few hundred files, like a whole pack from `nds2png.py`)
  gets its preview in pages of whole files, `green_numbers.png`,
  `green_numbers-2.png` and so on; slice lists which files and numbers each
  page holds. One preview that size runs out of memory, in the web page
  most of all. The numbers are the same as in one preview.

`recipes/example_green_folder_rse.json` / `_frlg.json` are worked examples
(a Green compilation in decomp format).

### HGSS / DPPt ROM-hack packs

Sprite packs made for HeartGold/SoulSilver or Diamond/Pearl/Platinum ROM
hacks come in the DS's own formats (`.RGCN`/`.RLCN` tiles and palettes,
`.btx` overworlds, `.BMD0` models). `nds2png.py` turns a folder of them into
PNGs, keeping the pack's folder names:

    python3 nds2png.py ./their-pack ./their-pack-png

Overworld files come out as `<name>_strip.png`: square frames one under the
next. Folder mode reads those directly with `"strip"` (frames per facing)
and `"first"` (the frame to start from); `"layout": "hgss"` sets the facing
order to up, down, left, right:

    "walk": { "file": "OWS BTX/1_070_strip.png", "strip": 4, "first": 0 },
    "run":  { "file": "OWS BTX/1_070_strip.png", "strip": 4, "first": 16 }

Trainer pics are decrypted on the way out (two 80x80 frames side by side).
Images the game builds from small pieces (animated back pics, some menus)
come out as loose parts, since the layout data lives in the ROM. Some files
in these packs replace whole game images and also hold the game's own art;
keep those out of any repo or release. `recipes/example_kris_lou_*.json`
are worked examples (LouLilie's HGSS Kris): `_folder` and `_rocket` for the
overworlds, `_pics` for the battle pics and intro from a small pasted sheet.

Sheets made for other games are other people's work: credit the artist, and
ask before shipping their art with a release.

## Wide sheets (bigger characters)

`frlg_wide_sheet.png` and `rse_wide_sheet.png` are the combined sheets with
32-wide frames where the game uses 16 (walk/run, decorating, and FRLG's surf
and field move), for characters drawn bigger than the game's own: Gen 4
overworld sprites are 17-20 pixels wide, for example. The mod takes either
width. Use `frlg_wide` or `rse_wide` in place of `frlg` or `rse` in any
command (`reference` centres the game's own art in the wider frames), and in
an importer recipe's `"family"`.

## Bigger frames (nothing cut off)

The mod also takes overworld sheets with bigger frames than the game's, up
to 64x64 with an even width (not underwater): extra rows go on top,
and a `frames.json` next to the sheet says how many rows hang below the
feet, `{ "fishing.png": { "below": 7 } }`.

- A folder recipe with `"grow": true` keeps whatever a frame would lose:
  any sheet whose art goes past the game's frame is also written to
  `<out>/grown/` with frames just big enough (the same on both sides, so
  it stays centred), plus `frames.json` when rows hang below. The combined
  sheet keeps the cut version, so after `pack`, copy everything in
  `grown/` into the look's `gen3/<family>/` folder.
- With `"mount": true` surf files, `"grow"` keeps the Pokémon centred on the
  tile where the artist drew it, instead of moving a facing over to fit.
  The blob still gets the 32x32 under the player; anything the Pokémon
  has outside it goes into wider `surf.png` frames, drawn with the player.
- `dive --underwater` reads a bigger `surf.png` too, taking the game-size
  frame around the player.
- `feet` reads bigger frames and `frames.json`, so run `feet --match`
  after copying them in.

## Too big for the frame: shrink

Battle back pics and portraits from later games are often bigger than the
game's frames (Gen 4 back pics run up to about 80 wide; the battle draws
64x64). By default the importer cuts off what doesn't fit, with a warning.
List sections under `"shrink"` in a recipe to scale those sprites down to fit
instead (nearest pixel, keeping their shape):

    "shrink": ["front", "back"]

The game draws everything into its 240x160 screen before enlarging it, so
shrinking here looks the same as anything the game could do: some rows and
columns drop out. Treat it as a starting point to tidy up by hand.
