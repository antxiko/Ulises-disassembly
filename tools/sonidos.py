#!/usr/bin/env python3
"""La musica y los efectos: se ejecuta el motor de sonido del juego (0x8584) una vez por interrupcion, a 50 Hz, se apunta lo que escribe en
el PSG y se sintetiza. La musica es una vuelta entera: hasta que el estado de los tres canales se repite.

Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as P  # noqa: E402

SONIDOS = {"musica": 0x2826, "trueno": (0x88B1,), "agua": (0x88E6, 0x88F2), "estatua": (0x8902, 0x893A, 0x891E), "martillazo": (0x8956,), "serpiente": (0x8968, 0x8978, 0x8988), "muerte": (0x89AA, 0x89BA, 0x89C9)}
# los tres canales con sus pilas, donde acaban, la rutina de cada interrupcion, la que pone una partitura en un canal, y la que calla
INI, FIN, TOCA, PON, CALLA = 0x8D97, 0x8E02, 0x8584, 0x8530, 0x281A


def graba(nombre, tope=50 * 600):
    """([escrituras de cada interrupcion], por cual vuelve a empezar o None)"""
    g = P.partida()
    g.llama(CALLA)
    for _ in range(5):
        g.llama(TOCA)
    if nombre == "musica":
        g.llama(SONIDOS[nombre])
    else:
        for k, a in enumerate(SONIDOS[nombre]):               # cada partitura, en su canal
            g.llama(PON, a=k, hl=a)
    g.z.iff = 0
    g.al_psg()
    out, vistos = [], {}
    for k in range(tope):
        e = bytes(g.mem[INI:FIN])
        if e in vistos:
            n, a = k - vistos[e], vistos[e]
            while a and out[a - 1] == out[a - 1 + n]:         # lo que suena ya se repetia antes que el estado entero
                a -= 1
            return out[:a + n], a
        vistos[e] = k
        g.llama(TOCA)
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
        if not any(g.mem[INI + 25 * c] & 0x80 for c in range(3)):
            return out, None
    raise RuntimeError("no acaba: " + nombre)


def main(d):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, desarrolla, sintetiza
    os.makedirs(d, exist_ok=True)
    for n in SONIDOS:
        cu, v = graba(n)
        todo, fundido = desarrolla(cu, v, hz=50, fundido=4.0)
        w = sintetiza(todo, hz=50, psg0={7: 0xB8})
        if len(w) < MUESTREO:
            w = np.concatenate([w, np.zeros(MUESTREO - len(w), np.int16)])
        a_mp3(w, os.path.join(d, n + ".mp3"), fundido, hz=50)
        print("%-16s %6.2f s, vuelve a %s, %d bytes" % (n, len(cu) / 50, v, os.path.getsize(os.path.join(d, n + ".mp3"))))


if __name__ == "__main__":
    main(sys.argv[1])
