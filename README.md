# Sirius' Turmoil - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Sirius' Turmoil** (ASCII, 1984) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 4,473 bytes of code and 11,911 of named data; not one byte unassigned.
- **42.7 %** of the instructions commented, 221 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The level that is repeated 256 times and the Apple II inside: [SECRETS](docs/SECRETS.md).
- The enemies, one by one, and what they are worth: [THE GAME](docs/THE-GAME.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/SiriusTurmoil-disassembly/>
(in Spanish: <https://antxiko.github.io/SiriusTurmoil-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `sirius.rom` (sha1 `6b496a50...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
