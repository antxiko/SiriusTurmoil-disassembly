# Sirius' Turmoil - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Sirius' Turmoil** (ASCII, 1984) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 4.473 bytes de código y 11.911 de datos con nombre; ni un byte sin asignar.
- **42,7 %** de las instrucciones comentadas, 221 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- El nivel que se repite 256 veces y el Apple II que hay dentro: [SECRETOS](docs/es/SECRETOS.md).
- Los bichos, uno a uno, con lo que valen: [EL JUEGO](docs/es/EL-JUEGO.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/SiriusTurmoil-disassembly/es/>
(en inglés: <https://antxiko.github.io/SiriusTurmoil-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `sirius.rom` (sha1 `6b496a50...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
