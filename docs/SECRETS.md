# Secrets

## Level 9 is repeated 256 times

After nine, the game keeps a count of how many laps are left. When it reaches zero it sets it to four and sends you **to level 6**. But nobody sets it to four at power-on: it starts at zero, and zero minus one is 255.

So the first time you have to clear level nine **256 times** to get out of it. That is 57,600 enemies. After that, yes, every four.

We checked it by finishing the level by hand, setting the enemies left to zero: on the 256th time, six comes up.

## A cartridge that damages itself

When the game is over, it writes a zero **over its own program**, in the explosion routine. On a cartridge nothing happens, because it cannot be written to. In a copy loaded into memory it does: the next explosion runs something else.

It looks like a trap for copies. Nothing says so, but there is no other reason for it to be there.

## There is an Apple II inside the cartridge

The game takes up little more than half of the 16 KB. At the end is what was in the memory of the computer used to write it:

- A file name, **MSX TURMOIL**, written the way an **Apple II** stored it.
- Another file, **HELLO**, three times: the program that starts by itself on Apple disks.
- A piece of **DOS 3.3**, that computer's disk system, in the code of its processor, the 6502.

It fits: Sirius Software made games for the Apple II.

## The asterisk

On the title screen, the `*` key **skips the wait** and goes straight to the demo. That is what the code says: you do not need it to play, and the game does not mention it.

## An earlier title

There is still a routine that painted another version of the title, and that nothing calls any more.

## The zeros at the top

![stray zeros](imagenes/ceros.png)

Sometimes the screen looks like this, with its first three rows full of zeros. It is not a scoreboard: it is **the sprites, copied to the wrong place**. The whole game runs inside the screen interrupt, and if another one arrives while it is copying the sprites, the copy carries on from wherever the other one left the pointer.

It depends on the exact moment the title ends. On our emulator, trying a hundred moments, it happens in 21. The zeros stay until the title comes up again.
