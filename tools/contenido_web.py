#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = "Sirius' Turmoil"
EDITOR = 'ASCII'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/SiriusTurmoil-disassembly'
SHA1 = '6b496a50626c3e67dfe49c15a3847448dbeb05a8'
TAM = 16384
CODIGO = 4473
DATOS = 11911
RUTINAS = 221
INSTRUCCIONES = 2059
COMENTARIOS = 879


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': "<em>Sirius' Turmoil</em> es un juego de ASCII de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de sus "
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': "<em>Sirius' Turmoil</em> is a 1984 ASCII game for the MSX. All rights in the game remain with their holders. This is "
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': "Sirius' Turmoil - desensamblado comentado",
        'claim': 'Siete calles, una nave en medio y bichos por los dos lados. Aqu&iacute; est&aacute;n <b>todos, con lo que '
                 'valen</b>, el &uacute;ltimo nivel, que por un descuido <b>se repite 256 veces</b>, y los restos de <b>un Apple '
                 'II dentro del cartucho</b>.',
        'ficha': ['<b>ASCII, 1984</b>',
                  '<b>Sirius Software, por Uriah Barnett</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>6b496a50...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': "Sirius' Turmoil - commented disassembly",
        'claim': 'Seven lanes, a ship in the middle and enemies from both sides. Here are <b>all of them, with what they are '
                 'worth</b>, the last level, which by an oversight <b>is repeated 256 times</b>, and the remains of <b>an Apple '
                 'II inside the cartridge</b>.',
        'ficha': ['<b>ASCII, 1984</b>',
                  '<b>Sirius Software, by Uriah Barnett</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>6b496a50...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the enemies, the tank and the prize',
   'los bichos, el tanque y el premio'),
  ('THE-LEVELS.html',
   'LOS-NIVELES.html',
   'The levels',
   'Los niveles',
   'nine, and what comes after',
   'nueve, y lo que viene despu&eacute;s'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'eleven, in MP3', 'once, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', '256 laps and an Apple II', '256 vueltas y un Apple II')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'a game inside the interrupt',
   'un juego dentro de la interrupci&oacute;n')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
