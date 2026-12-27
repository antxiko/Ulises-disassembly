#!/usr/bin/env python3
"""Las zonas, las figuras y las listas del juego, leidas de los datos de la cinta (work/juego.raw) igual que las lee el codigo."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "work", "juego.raw"), "rb") as _f:
    M = bytes(0x100) + _f.read()


def w(a):
    return M[a] | M[a + 1] << 8


def _signo(v):
    return v - 256 if v & 0x80 else v


ZONAS, LOSETAS, COLORES = 0x7499, w(0x33CF), w(0x33D1)
ANCHO, FILAS = 608, 16                                        # de cada zona, en losetas
TIPOS, CUANTOS, LISTA, LISTA_TITULO = 0x479E, 34, 0x4A55, 0x4B4A
POSTURAS = [w(TIPOS + 7 * k + 5) for k in range(CUANTOS)]


def zona(z):
    """(mapa, celdas, bloques, alto de la ventana, columna donde empieza)"""
    return [w(ZONAS + 10 * z + 2 * k) for k in range(5)]


def mapa(z):
    """Una zona en losetas: 8 filas de 76 celdas; una celda son cuatro bloques en fila, y un bloque, cuatro losetas."""
    m, celdas, bloques = zona(z)[:3]
    g = [[0] * ANCHO for _ in range(FILAS)]
    for f in range(FILAS // 2):
        for c in range(ANCHO):
            q = bloques + 4 * M[celdas + 4 * M[m + f * 76 + c // 8] + (c // 2 & 3)] + (c & 1)
            g[2 * f][c], g[2 * f + 1][c] = M[q], M[q + 2]
    return g


def loseta(n):
    """Sus ocho lineas y su color, que es uno para toda la loseta."""
    return M[LOSETAS + 8 * n:LOSETAS + 8 * n + 8], M[COLORES + n]


def lista(a=LISTA):
    """[(tipo, Y, X)], en puntos."""
    r = []
    while M[a] != 0xFF:
        r.append((M[a], M[a + 1], w(a + 2)))
        a += 4
    return r


def posturas(t):
    a = p = POSTURAS[t]
    cortes, r = set(POSTURAS) | {0x4A0A}, []
    while a == p or a not in cortes:
        r.append(w(a))
        a += 2
    return r


def _simple(d, rev, g, y0, x0, tinta=1):
    an, al = M[d], M[d + 1]
    if al & 0x80:                                             # ocho puntos por byte, sin mascara; el ancho va en medios bytes
        n = an >> 1
        for y in range(al & 0x7F):
            for x in range(8 * n):
                if M[d + 2 + y * n + x // 8] & 0x80 >> (x & 7):
                    g[(y0 + y, x0 + (8 * n - 1 - x if rev else x))] = tinta
        return
    for y in range(al):                                       # cuatro puntos por byte: la tinta arriba y lo que tapa abajo
        for x in range(an):
            v = M[d + 2 + y * an + x]
            for k in range(4):
                c = (y0 + y, x0 + (4 * an - 1 - 4 * x - k if rev else 4 * x + k))
                if v >> 7 - k & 1:
                    g[c] = tinta
                elif v >> 3 - k & 1:
                    g[c] = 0


def figura(z, partes=4):
    """{(y, x): 0 negro o 1 tinta}; partes: cuantos trozos lleva, en los dos que crecen (el campo 7 de su ficha)."""
    g, rev, d = {}, z >> 15, z & 0x7FFF
    b = M[d]
    if not b & 0x80:
        _simple(d, rev, g, 0, 0)
        return g
    n, q = b & 0x7F, w(d + 3)
    if not n:                                                 # una figura, y encima los trozos que diga su ficha
        _simple(w(d + 1) & 0x7FFF, rev, g, 0, 0)
        n = partes
    for _ in range(n):
        p = w(q + 3)
        _simple(p & 0x7FFF, (p >> 15) ^ rev, g, _signo(M[q]), 4 * _signo(M[q + 2] if rev else M[q + 1]))
        q += 5
    return g
