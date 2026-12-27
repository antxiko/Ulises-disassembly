# Under the hood

## The figures

| | |
|---|---|
| Dump | sha1 `a1c6d3ec005717f341991e43d28c7a45ae2b55cb` |
| Bytes in the listings | 45,825 |
| Code | 10,438 bytes |
| Data, all of it named | 35,387 bytes |
| Instructions | 5,000, 4,529 of them commented: 90.6% |

Reassembled, the two listings give **the whole tape, byte for byte**.

The names of the routines, variables and data were written by hand, and so were some comments. The rest is written by a program of ours from those names.

## The two listings

- `cargador.asm`: what `BLOAD"CAS:",R` loads. It is the same, byte for byte, as *Gonzzalezz*'s.
- `juego.asm`: the game, from 0x0100 to 0xB000. The engine is that of Opera's other 1989 games.

## The map, in three layers

Each zone is **8 rows of 76 cells**. A cell is four blocks in a row, and a block is four tiles of 8 × 8 pixels with a single colour. The four whole zones take up 7 KB, not counting the tile drawings.

## What moves in the background

- **The sea** on the coast is two tiles that are rotated pixel by pixel at every step.
- **The water** on the island and **the fire** underground are done by swapping some drawings for others, and swapping them back on the next step.

## The enemies

There are **61 things** on the map, but many are not enemies: they are **places enemies come from**. One keeps letting out harpies, another rocks, another warriors. That is why they never run out.

There are 34 types, at seven bytes each: how far it may stray from view, its everyday routine, the table of its states and that of its drawings. The hero is type 0.

| In `juego.asm` | |
|---|---|
| `t_heroe` (0x2ADC) | the hero, every turn |
| `pon_zona` (0x2BA5) | setting up a zone |
| `sube_de_zona` (0x2BFD) | climbing a rope to the next zone |
| `h_final` (0x2CD9) | the ending |
| `pierde_una_vida` (0x2EE8) | losing a life |
| `t_serpiente` (0x304C) | the serpent |
| `guerrero_anda` (0x3126) | the warrior who turns into a pig |
| `t_esqueleto` (0x321E) | the skeleton |
| `t_estatua` (0x329C) | touching a statue |
| `t_tormenta` (0x82E4) | the storm |
| `mueve_el_fondo` (0x840F) | what moves in the background |
| `truco` (0x849E) | the cheat |


## Checked

- The four zones, drawn from the data, against the map the game builds, from end to end: **0 tiles different**.
- The address of every drawing, the same one the game works out.
- By running it: the cheat, on the rope and on the ground; the six ropes that join the zones, both ways; the six hammer blows for the serpent; the warrior turning into the pig; the three lives a statue gives back; the ending with twelve; the water, and running out of lives.

**Not checked:** we have not played a whole game, from the first statue to the last.

## Rebuilding it

Put your tape in the root as `ulises.tsx` and run `make`. With an MSX1 BIOS in the `MSX_BIOS` variable, `make imagenes`, `make gif`, `make sonidos` and `make test_juego` rebuild the rest.
