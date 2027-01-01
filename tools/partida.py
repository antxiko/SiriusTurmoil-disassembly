#!/usr/bin/env python3
"""Un piloto: ensaya, en copias de la maquina, a donde mover la nave en el medio segundo que viene, y se queda con lo que mas bichos tira sin
que la maten. El boton va siempre apretado: el juego deja un disparo en cada calle. Solo usa teclas: los cursores y el espacio."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

LADO = ("arriba", "abajo", "izquierda", "derecha")


def al_empezar(m):
    """Del titulo a la demostracion. El titulo se acorta, y se elige en que momento del cuadro acaba: una de cada cinco veces, la interrupcion
    pilla a medias la copia de los sprites y deja los primeros renglones llenos de ceros."""
    m.hasta(0xA109, tope=3000)
    m.hasta(0xA10E, tope=10)
    m.z.b, m.z.d, m.z.e = 1, 0, 200
    m.hasta(0x8239, tope=3000)
    m.cuadros(60)


class Partida:
    def __init__(self, nivel=1, m=None):
        """Con INTRO. Para otro nivel, SELECT, que es como lo elige el juego."""
        m = self.m = m or Maquina()
        self.ve, self.fin = None, None
        al_empezar(m)
        for _ in range(nivel - 1):
            m.pulsa("select")
            m.cuadros(6)
            m.pulsa()
            m.cuadros(20)
        m.pulsa("intro")
        m.cuadros(6)
        m.pulsa()
        self.empieza()

    def empieza(self):
        """Espera a que acaben las rayas del cambio de nivel, o la explosion."""
        self.fin = None
        self.m.pulsa()
        self.cuadros(2)
        while self.b(0xC2B2) or self.b(0xC2CA):
            self.cuadros(1)

    def b(self, a):
        return self.m.mem[a]

    def cuadros(self, n):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()

    def puntos(self):
        return int("%02x%02x%02x" % tuple(self.m.mem[0xC200:0xC203]))

    def nivel(self):
        return self.b(0xC2AF)

    def faltan(self):
        return self.b(0xC2C8)

    def rato(self, t, n=4):
        """N cuadros con esa tecla y el disparo. Apunta si la nave explota o se pasa de nivel."""
        self.m.pulsa("espacio", *((t,) if t else ()))
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()
            if self.b(0xC2B2):
                self.fin = "explota"
            elif self.b(0xC2CA):
                self.fin = "nivel"
            if self.fin:
                return

    def nota(self, p0):
        if self.fin == "explota":
            return -99999
        v = self.puntos() - p0 - 12 * self.faltan() + (5000 if self.fin == "nivel" else 0)
        c = self.b(0xC288)
        mira = self.b(0xC28B)                                               # lo que viene hacia la nave, en su calle
        q = self.b(0xC29D + c)
        if q not in (0xF6, 7, 8, 0x0A) and (self.b(0xC28D + c) != 0) != (mira != 0):
            v -= 15
        if q == 8:
            v += 30
        if q == 7:                                                          # el que persigue: al centro, y a otra calle
            v -= 60 + 10 * abs(self.b(0xC2B7) - 15)
        return v + (40 if self.b(0xC2C6) else 0) - (30 if self.b(0xC28C) in range(1, 60) else 0)

    def juega(self, hondo=9, ancho=14, cuantas=2):
        m, ve = self.m, self.ve
        self.ve, e0, p0 = None, m.guarda(), self.puntos()
        haz = [(0, (), e0, None)]
        for _ in range(hondo):
            nuevo, vistos = [], set()
            for v, js, e, fin in haz:
                if fin:
                    nuevo.append((v, js, e, fin))
                    continue
                for t in (None,) + LADO:
                    m.recupera(e)
                    self.fin = None
                    self.rato(t)
                    c = bytes(m.mem[0xC200:0xC2D0])
                    if c in vistos:
                        continue
                    vistos.add(c)
                    nuevo.append((self.nota(p0), js + (t,), m.guarda(), self.fin))
            nuevo.sort(key=lambda z: -z[0])
            haz = nuevo[:ancho]
        m.recupera(e0)
        self.ve, self.fin = ve, None
        for t in haz[0][1][:cuantas]:
            self.rato(t)
            if self.fin:
                return
