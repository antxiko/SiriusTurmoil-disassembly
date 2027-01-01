# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 4.473 bytes |
| Datos | 11.911 bytes |
| Instrucciones | 2.059 |
| Comentadas | 879, el 42,7 % |
| Rutinas y etiquetas | 221 |
| sha1 del volcado | `6b496a50626c3e67dfe49c15a3847448dbeb05a8` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 88 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina de la BIOS es cada cosa.

## Un juego dentro de la interrupción

El programa principal no hace nada: da vueltas esperando a que toque volver al título (`espera_mucho_rato`, 0x8239). El juego entero va colgado de la interrupción de la pantalla (`interrupcion`, 0x8004), una vuelta por cuadro: mandos, bichos, nave, disparos, choques, sonido y marcador.

## Una calle, un número

No hay lista de bichos. Cada calle tiene un byte que dice **qué hay en ella**, otro con el lado y otro con la velocidad. Por eso nunca hay dos en la misma calle, y por eso un disparo solo tiene que mirar la suya.

Cada bicho son **tres sprites**, uno por color, puestos uno encima de otro; para animarlo se cambia el dibujo del segundo.

![los dibujos](../imagenes/sprites.png)

*Los 51 dibujos de los sprites. Sueltos no se reconocen: se montan de tres en tres.*

La nave no es un sprite: son cuatro caracteres.

## Qué sale y por dónde

Un registro que va dando vueltas (`azar_y_reloj`, 0x900B) da a la vez la clase y la calle (`sale_otro_bicho`, 0x87C6). Si esa calle está ocupada, no sale nada y prueba en el cuadro siguiente. Hay ocho números para siete bichos: el que sobra pone **un hueco que no se ve**, y es lo que hace que a veces haya un respiro.

## La pantalla se apaga

Con nueve minutos sin cambiar de calle, el juego **apaga la imagen**. Seguramente, para no quemar el televisor.

## Lo que sobra

- Dos tablas que no lee nadie.
- La rutina del título anterior.
- Unos 7,5 KB al final, entre ceros y restos del Apple II.

## Qué se ha comprobado

- El programa de las imágenes ha jugado en nuestro emulador, solo con las teclas, partidas que empiezan en los niveles 1, 4, 7 y 9. No lo ha acabado: no tiene final.
- Los nueve números con rayas y las 256 vueltas del nivel nueve, cambiando la memoria a mano.
- El asterisco y la trampa de la copia en memoria los hemos leído, no probado.
- No está probado en un MSX de verdad.
