# Por dentro

## Las cifras

| | |
|---|---|
| Volcado | sha1 `a1c6d3ec005717f341991e43d28c7a45ae2b55cb` |
| Bytes en los listados | 45.825 |
| Código | 10.438 bytes |
| Datos, todos con nombre | 35.387 bytes |
| Instrucciones | 5.000, comentadas 4.529: el 90,6 % |

Reensamblados, los dos listados dan **la cinta entera, byte a byte**.

A mano van los nombres de las rutinas, de las variables y de los datos, y algunos comentarios. El resto lo escribe un programa nuestro a partir de esos nombres.

## Los dos listados

- `cargador.asm`: lo que se carga con `BLOAD"CAS:",R`. Es el mismo, byte a byte, que el de *Gonzzalezz*.
- `juego.asm`: el juego, de 0x0100 a 0xB000. El motor es el de los demás juegos de Opera de 1989.

## El mapa, en tres pisos

Cada zona son **8 filas de 76 celdas**. Una celda son cuatro bloques en fila, y un bloque, cuatro losetas de 8 × 8 puntos con un solo color. Las cuatro zonas enteras ocupan 7 KB, sin contar los dibujos de las losetas.

## Lo que se mueve en el fondo

- **El mar** de la costa son dos losetas que se giran punto a punto en cada paso.
- **El agua** de la isla y **el fuego** del subterráneo se hacen cambiando unos dibujos por otros, y al paso siguiente al revés.

## Los enemigos

Hay **61 cosas** en el mapa, pero muchas no son enemigos sino **sitios de donde salen**: hay uno que va soltando arpías, otro rocas, otro guerreros. Por eso no se acaban nunca.

Hay 34 tipos, a siete bytes cada uno: cuánto puede alejarse de la vista, su rutina de siempre, la tabla de sus estados y la de sus dibujos. El héroe es el tipo 0.

| En `juego.asm` | |
|---|---|
| `t_heroe` (0x2ADC) | lo del héroe en cada vuelta |
| `pon_zona` (0x2BA5) | preparar una zona |
| `sube_de_zona` (0x2BFD) | subir de zona por una cuerda |
| `h_final` (0x2CD9) | el final |
| `pierde_una_vida` (0x2EE8) | perder una vida |
| `t_serpiente` (0x304C) | la serpiente |
| `guerrero_anda` (0x3126) | el guerrero que se vuelve cerdo |
| `t_esqueleto` (0x321E) | el esqueleto |
| `t_estatua` (0x329C) | tocar una estatua |
| `t_tormenta` (0x82E4) | la tormenta |
| `mueve_el_fondo` (0x840F) | lo que se mueve en el fondo |
| `truco` (0x849E) | el truco |


## Comprobado

- Las cuatro zonas, dibujadas con los datos, contra el mapa que monta el juego, de punta a punta: **0 losetas distintas**.
- La dirección de cada dibujo, igual a la que calcula el juego.
- Ejecutado: el truco, en la cuerda y en el suelo; las seis cuerdas que unen las zonas, en los dos sentidos; los seis martillazos de la serpiente; el cambio del guerrero al cerdo; las tres vidas que devuelve una estatua; el final con doce; el agua, y quedarse sin vidas.

**Sin comprobar:** no hemos jugado una partida entera, de la primera estatua a la última.

## Rehacerlo

Pon tu cinta en la raíz como `ulises.tsx` y ejecuta `make`. Con la BIOS de un MSX1 en la variable `MSX_BIOS`, `make imagenes`, `make gif`, `make sonidos` y `make test_juego` rehacen lo demás.
