# Secretos

## El nivel 9 se repite 256 veces

Después del nueve, el juego lleva una cuenta de cuántas vueltas faltan. Al llegar a cero la pone a cuatro y te manda **al nivel 6**. Pero nadie la pone a cuatro al encender: empieza en cero, y restarle uno a cero da 255.

Así que la primera vez hay que pasar el nivel nueve **256 veces** para salir de él. Son 57.600 bichos. A partir de ahí sí, cada cuatro.

Lo hemos comprobado acabando el nivel a mano, poniendo a cero los bichos que faltan: a la vez 256 sale el seis.

## Un cartucho que se estropea a sí mismo

Cuando se acaba la partida, el juego escribe un cero **encima de su propio programa**, en la rutina de la explosión. En un cartucho no pasa nada, porque no se puede escribir en él. En una copia cargada en la memoria, sí: la siguiente explosión ejecuta otra cosa.

Parece una trampa contra las copias. No hay nada que lo diga, pero tampoco otra razón para estar ahí.

## Dentro del cartucho hay un Apple II

El juego ocupa poco más de la mitad de los 16 KB. Al final quedó lo que tenía en la memoria el ordenador con el que se grabó:

- El nombre de un fichero, **MSX TURMOIL**, escrito como lo guardaba un **Apple II**.
- Otro fichero, **HELLO**, tres veces: el programa que arranca solo en los discos de Apple.
- Un trozo del **DOS 3.3**, el sistema de disco de aquel ordenador, en el código de su procesador, el 6502.

Encaja: Sirius Software hacía juegos para el Apple II.

## El asterisco

En el título, la tecla `*` **salta la espera** y va directa a la demostración. Según el código: no hace falta para jugar, y el juego no lo dice.

## Un título anterior

Queda una rutina que pintaba otra versión del título, y que ya nadie llama.

## Los ceros de arriba

![ceros de sobra](../imagenes/ceros.png)

A veces la pantalla sale así, con los tres primeros renglones llenos de ceros. No es un marcador: son **los sprites, copiados donde no tocaba**. Todo el juego corre dentro de la interrupción de la pantalla, y si otra llega mientras está copiando los sprites, la copia sigue donde la otra dejó el puntero.

Depende del momento exacto en que se acaba el título. En nuestro emulador, probando cien momentos, pasa en 21. Los ceros se quedan hasta que vuelve a salir el título.
