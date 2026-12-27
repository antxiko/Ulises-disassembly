"""El juego ejecutado (tools/maquina.py): lo que dice la web, comprobado. Necesita numpy, PIL y la BIOS de un MSX1."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import partida as P  # noqa: E402


def espera(g, f, tope=200, j=None):
    for k in range(tope):
        if f(g):
            return k
        (j.una(g) if j else g.vueltas())
    raise AssertionError("no pasa")


def aparta(g):
    """Fuera todos los enemigos y sus sitios."""
    a = g.w(0x33DD)
    while g.mem[a] != 0xFF:
        g.mem[a] = 0
        a += 6
    for k in range(10):
        g.mem[P.FICHAS + 17 * k] = 0


def pon(g, tipo, dx=40, dy=0, **campos):
    """Uno de ese tipo, cerca del heroe"""
    f = P.FICHAS
    for j in range(17):
        g.mem[f + j] = 0
    x, y, _e = P.heroe(g)
    g.mem[f], g.mem[f + 0xB], g.mem[f + 0xC] = 0x80, tipo, y + dy & 255
    P.pon2(g, f + 0xD, x + dx)
    for k, v in campos.items():
        g.mem[f + int(k[1:], 16)] = v
    return f


def a_la_cuerda(x):
    """De un salto, desde treinta puntos mas alla"""
    g = P.partida()
    lado = "O" if x == 9756 else "P"
    P.lleva(g, x + 30 if lado == "O" else max(x - 30, 4864 * (x // 4864)), 60)
    aparta(g)
    g.mem[P.ESTADO] = 0
    g.pulsa(lado, "Q")
    espera(g, lambda g: P.heroe(g)[2] == 3, 10)
    g.pulsa()
    return g


def en_suelo():
    g = P.partida()
    P.lleva(g, 700, 0)
    aparta(g)
    g.pulsa("P")
    g.vueltas(3)
    g.pulsa()
    espera(g, lambda g: P.heroe(g)[2] == 0)
    return g


class Dibujos(unittest.TestCase):
    def test_las_zonas_son_las_del_juego(self):
        """Las losetas que monta el juego, de punta a punta, contra tools/formatos.py: 0 distintas."""
        g, mal = P.partida(), 0
        for z in range(4):
            g.llama(0x2BA5, a=z)
            m = F.mapa(z)
            for x in range(0, 608, 32):
                P.pon2(g, P.COLUMNA, 608 * z + x)
                g.llama(0x35BA)
                mal += sum(g.mem[0x8E03 + 32 * j + i] != m[j][x + i] for j in range(16) for i in range(32))
        self.assertEqual(mal, 0)

    def test_los_dibujos_de_las_posturas(self):
        g = P.partida()
        for t in range(F.CUANTOS):
            for k, z in enumerate(F.posturas(t)):
                g.z.l, g.z.c = t, k
                g.llama(0x38DD)
                self.assertEqual(g.z.h << 8 | g.z.l, (z & 0x7FFF) + 2, (t, k))


class Partida(unittest.TestCase):
    def test_empieza_con_tres_vidas(self):
        g = P.partida()
        self.assertEqual((g.mem[P.VIDAS], g.mem[P.ESTATUAS], g.mem[P.PIERDE]), (3, 0, 1))

    def test_la_estatua(self):
        """Una estatua mas, y tres vidas otra vez."""
        g = en_suelo()
        g.mem[P.VIDAS] = 1
        pon(g, 21, 0)
        espera(g, lambda g: g.mem[P.ESTATUAS] == 1, 5)
        self.assertEqual(g.mem[P.VIDAS], 3)

    def test_doce_estatuas_y_el_final(self):
        g = en_suelo()
        g.mem[P.ESTATUAS] = 11
        pon(g, 21, 0)
        espera(g, lambda g: g.w(0x0122) == 0x2786, 80)

    def test_seis_martillazos_a_la_serpiente(self):
        g = en_suelo()
        g.mem[P.PIERDE] = 0
        g.mem[P.HEROE + 1] = 0
        f, n = pon(g, 10, 60), 0
        g.vueltas()
        self.assertEqual(g.mem[P.SERPIENTE], 6)
        for _ in range(200):
            if g.mem[P.SERPIENTE] == 0:
                break
            g.mem[P.RESPIRO], antes = 10, g.mem[P.SERPIENTE]
            g.pulsa(*(() if g.mem[P.MARTILLO] & 0x80 else ("espacio",)))
            g.vueltas()
            n += g.mem[P.SERPIENTE] < antes
        self.assertEqual(n, 6)
        g.vueltas(2)
        self.assertEqual(sum(1 for x in P.fichas(g) if x[1] == 12), 4)

    def test_guerrero_y_cerdo(self):
        """Cada dieciseis vueltas, uno se vuelve el otro."""
        g = en_suelo()
        f, v = pon(g, 15, 100, _8=8), []
        for _ in range(60):
            g.mem[P.RESPIRO] = 10
            P.pon2(g, f + 0xD, 780)
            g.vueltas()
            v.append(g.mem[f + 0xB])
        c = [k for k in range(1, 60) if v[k] != v[k - 1]]
        self.assertTrue(len(c) >= 3 and all(b - a == 16 for a, b in zip(c, c[1:])), c)

    def test_el_truco(self):
        """E y V a la vez, colgado de una cuerda: morir no quita vidas."""
        for teclas, queda in (((), 2), ((("E"), ("V")), 3)):
            g = P.partida()
            P.lleva(g, 1086, 22)
            aparta(g)
            espera(g, lambda g: P.heroe(g)[2] == 3, 20)
            g.pulsa(*teclas)
            g.vueltas(2)
            g.pulsa()
            pon(g, 3, 0)
            espera(g, lambda g: P.heroe(g)[2] == 1, 10)
            self.assertEqual(g.mem[P.VIDAS], queda)

    def test_en_el_suelo_el_truco_no_vale(self):
        g = en_suelo()
        g.pulsa("E", "V")
        g.vueltas(3)
        self.assertEqual(g.mem[P.PIERDE], 1)

    def test_las_cuerdas_llevan_de_zona_en_zona(self):
        """Hacia arriba, por las tres; y de la ultima se baja."""
        for x, tecla, z in ((4668, "Q", 1), (9556, "Q", 2), (9756, "Q", 3), (4932, "A", 0), (14444, "A", 1), (14620, "A", 2)):
            with self.subTest(x=x):
                g = a_la_cuerda(x)
                g.pulsa(tecla)
                espera(g, lambda g: g.mem[P.ZONA] == z, 40)

    def test_la_zona_2_se_cruza_hacia_la_izquierda(self):
        g = a_la_cuerda(9556)
        g.pulsa("Q")
        espera(g, lambda g: g.mem[P.ZONA] == 2, 60)
        self.assertGreater(P.heroe(g)[0], 9728 + 4600)

    def test_sin_vidas_se_acaba(self):
        g = en_suelo()
        g.mem[P.VIDAS] = 1
        pon(g, 3, 0)
        espera(g, lambda g: g.mem[0x9851] == 1, 120)

    def test_el_mar(self):
        g = P.partida()
        P.lleva(g, 3900, 60)
        aparta(g)
        P.pon2(g, P.HEROE + 0xD, 3180)
        espera(g, lambda g: P.heroe(g)[2] == 9, 60)


if __name__ == "__main__":
    unittest.main()
