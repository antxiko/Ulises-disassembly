# Ulises - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Ulises** (Opera Soft, 1989) para MSX, una cinta.

- **100 %** del binario explicado: 10.438 bytes de código y 35.387 de datos con nombre; ni un byte sin asignar.
- **90,6 %** de las instrucciones comentadas, 605 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las cuatro zonas enteras, y por qué cuerda se pasa de una a otra: [EL MAPA](docs/es/EL-MAPA.md).
- Un truco que solo funciona colgado de una cuerda, y el guerrero que se vuelve cerdo: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la cinta o de ejecutarla en nuestro propio emulador.

La web: <https://antxiko.github.io/Ulises-disassembly/es/>
(en inglés: <https://antxiko.github.io/Ulises-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `ulises.tsx` (sha1 `a1c6d3ec...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
