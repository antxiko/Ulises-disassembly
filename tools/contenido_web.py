#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Ulises'
EDITOR = 'Opera Soft'
ANIO = 1989
REPOSITORIO = 'https://github.com/antxiko/Ulises-disassembly'
SHA1 = 'a1c6d3ec005717f341991e43d28c7a45ae2b55cb'
TAM = 45825
CODIGO = 10438
DATOS = 35387
RUTINAS = 605
INSTRUCCIONES = 5000
COMENTARIOS = 4529


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Ulises</em> es un juego de Opera Soft de 1989 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Ulises</em> is a 1989 Opera Soft game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Ulises - desensamblado comentado',
        'claim': 'Ulises, un martillo y <b>doce estatuas</b> que encontrar. Aqu&iacute; est&aacute;n <b>las cuatro zonas '
                 'enteras</b>, <b>d&oacute;nde est&aacute; cada estatua</b> y qu&eacute; hace cada enemigo. Y un secreto: '
                 '<b>colgado de una cuerda, E y V a la vez</b>, y ya no se pierden vidas.',
        'ficha': ['Opera Soft - <b>1989</b>',
                  '<b>un</b> jugador',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>a1c6d3ec...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Ulises - commented disassembly',
        'claim': 'Ulysses, a hammer and <b>twelve statues</b> to find. Here are <b>the four whole zones</b>, <b>where each '
                 'statue is</b> and what every enemy does. And a secret: <b>hang from a rope, press E and V together</b>, and '
                 'you no longer lose lives.',
        'ficha': ['Opera Soft - <b>1989</b>', '<b>one</b> player', '<b>tape</b>', '<b>MSX</b>, 64 KB', 'Dump <b>a1c6d3ec...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how it is played, and how it ends',
   'c&oacute;mo se juega y c&oacute;mo se acaba'),
  ('THE-MAP.html',
   'EL-MAPA.html',
   'The map',
   'El mapa',
   'the four zones, the twelve statues and the way through',
   'las cuatro zonas, las doce estatuas y el camino'),
  ('WHO-IS-WHO.html',
   'QUIEN-ES-QUIEN.html',
   'Who is who',
   'Qui&eacute;n es qui&eacute;n',
   'what each enemy does, and what the hammer does to it',
   'qu&eacute; hace cada enemigo y qu&eacute; le hace el martillo'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'one tune and six effects', 'una m&uacute;sica y seis efectos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'three signs, and all of them drawn',
   'tres letreros, y los tres dibujados')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the cheat, the pigs and the Italian copy',
   'el truco, los cerdos y la copia italiana')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'how the map, the sea and the enemies work',
   'c&oacute;mo van el mapa, el mar y los enemigos')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_carga.png'
