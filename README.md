# Ulises - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Ulises** (Opera Soft, 1989) for the MSX, a tape.

- **100 %** of the binary explained: 10,438 bytes of code and 35,387 of named data; not one byte unassigned.
- **90.6 %** of the instructions commented, 605 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The four whole zones, and which rope takes you from one to the next: [THE MAP](docs/THE-MAP.md).
- A cheat that only works while hanging from a rope, and the warrior who turns into a pig: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the tape or running it on our own emulator.

The site: <https://antxiko.github.io/Ulises-disassembly/>
(in Spanish: <https://antxiko.github.io/Ulises-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `ulises.tsx` (sha1 `a1c6d3ec...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
