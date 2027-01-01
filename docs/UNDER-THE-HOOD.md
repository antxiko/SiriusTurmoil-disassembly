# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 4,473 bytes |
| Data | 11,911 bytes |
| Instructions | 2,059 |
| Commented | 879, 42.7% |
| Routines and labels | 221 |
| sha1 of the dump | `6b496a50626c3e67dfe49c15a3847448dbeb05a8` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 88 are written by hand, besides the names of the routines; the rest say which variable, which data or which BIOS routine each thing is. Names and comments in the listing are in Spanish.

## A game inside the interrupt

The main program does nothing: it goes round waiting for the time to go back to the title (`espera_mucho_rato`, 0x8239). The whole game hangs from the screen interrupt (`interrupcion`, 0x8004), one turn per frame: controls, enemies, ship, shots, crashes, sound and score.

## One lane, one number

There is no list of enemies. Each lane has a byte saying **what is in it**, another for the side and another for the speed. That is why there are never two in the same lane, and why a shot only has to look at its own.

Each enemy is **three sprites**, one per colour, placed on top of each other; to animate it, the second one's picture is changed.

![the pictures](imagenes/sprites.png)

*The 51 sprite pictures. On their own they are hard to recognise: they are put together in threes.*

The ship is not a sprite: it is four characters.

## What comes out, and where

A register that keeps rotating (`azar_y_reloj`, 0x900B) gives both the kind and the lane (`sale_otro_bicho`, 0x87C6). If that lane is taken, nothing comes out and it tries again on the next frame. There are eight numbers for seven enemies: the spare one puts in **a gap you cannot see**, which is why you sometimes get a breather.

## The screen goes off

After nine minutes without changing lane, the game **turns the picture off**. Probably so as not to burn the television.

## Left over

- Two tables nothing reads.
- The routine for the earlier title.
- About 7.5 KB at the end, between zeros and remains of the Apple II.

## What has been checked

- The program behind the pictures has played on our emulator, using only the keys, games starting at levels 1, 4, 7 and 9. It has not finished the game: there is no ending.
- The nine numbers with stripes and the 256 laps of level nine, by changing memory by hand.
- The asterisk and the trap for copies in memory we have read, not tried.
- It has not been tried on a real MSX.
