#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Las partidas las juega partida.py con las teclas, y de cada una se guarda en
tools/jugadas.pkl.xz de donde sale y que teclas lleva, para repetirla igual. Los bichos se dibujan de las tablas de la ROM.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import lzma
import os
import pickle
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))



JUG = pickle.loads(lzma.open(os.path.join(AQUI, "jugadas.pkl.xz")).read())


def repite(nombre, graba_a=None):
    """Una jugada guardada: su punto de partida y sus teclas, de cuatro en cuatro cuadros."""
    e, teclas, cola = JUG[nombre]
    m = Maquina()
    m.recupera((J_BYTES(m) * len(e)).from_buffer_copy(e))
    c = Cinta(m, 2)
    c()
    for t in teclas:
        m.pulsa("espacio", *((t,) if t else ()))
        for _ in range(4):
            m.cuadros(1)
            c()
            if m.mem[0xC2B2] or m.mem[0xC2CA]:
                break
    m.pulsa()
    for _ in range(cola):
        m.cuadros(1)
        c()
    return m, c.t


def J_BYTES(m):
    import ctypes
    return ctypes.c_uint8


def al_titulo():
    m = Maquina()
    m.hasta(0xA109, tope=3000)
    m.cuadros(60)
    return m


def portada():
    png(al_titulo(), "portada")


def demo():
    m = Maquina()
    J.al_empezar(m)
    c = Cinta(m, 2)
    for _ in range(600):
        m.cuadros(1)
        c()
    gif(c.t, "demo")


def ceros():
    """Lo que pasa cuando la interrupcion pilla a medias la copia de los sprites."""
    m = Maquina()
    m.hasta(0x8239, tope=6000)
    m.cuadros(120)
    png(m, "ceros")


def jugadas():
    for n in JUG:
        gif(repite(n)[1], n)


def rayas():
    """El cambio de nivel, del 1 al 9: se sube con SELECT, y se pone a mano la cuenta que lo ensena."""
    m = Maquina()
    J.al_empezar(m)
    h = Image.new("RGB", (3 * 256, 3 * 192))
    for k in range(9):
        m.mem[0xC2AF], m.mem[0xC2CA] = k + 1, 0x0F
        m.cuadros(10)
        h.paste(imagen(m.indices()).convert("RGB"), (k % 3 * 256, k // 3 * 192))
        m.cuadros(150)
    h.save(os.path.join(CAR, "rayas.png"))


def _sprite(rom, pat, color, im, x, y, e):
    """Un sprite de 16 por 16. La rutina 847B copia los dibujos desde 0x9647."""
    b = rom[0x9647 - 0x8000 + pat * 8:][:32]
    for j in range(16):
        w = b[j] << 8 | b[16 + j]
        for i in range(16):
            if color and w >> (15 - i) & 1:
                im.paste(tuple(vdp.PALETA[color]), (x + i * e, y + j * e, x + i * e + e, y + j * e + e))


# de cada clase: su ficha de colores en la ROM, y que dibujos pone la rutina 8DF2 en cada postura (segundo sprite, y a veces el primero)
CLASES = [("0", 0x9137, (0x50, 0x54)), ("1", 0x9149, (0x58, 0x5C), (0x60, 0x64)), ("2", 0x914F, (0x70, 0x74)), ("3", 0x9155, (0x38, 0x3C)),
          ("4", 0x917F, (0xA4, 0xA0)), ("5", 0x9173, None), ("85", 0x915B, (0x30, 0x34)), ("6", 0x9167, (0x94, 0x98)),
          ("7", 0x9185, (0x04, 0x0C)), ("8", 0x913D, (0xB4, 0xBC), (0xB0, 0xB8)), ("A", 0x918B, (0xC4, 0xCC), (0xC0, 0xC8))]


def bichos():
    from maquina import ROM
    e = 5
    for n, t, seg, *pri in CLASES:
        ims = []
        for p in range(2):
            h = Image.new("RGB", (18 * e, 18 * e), (0, 0, 0))
            f = list(ROM[t - 0x8000:t - 0x8000 + 6])
            if seg:
                f[2] = seg[p]
            if pri:
                f[0] = pri[0][p]
            for q in (4, 2, 0):
                _sprite(ROM, f[q], f[q + 1] & 15, h, e, e, e)
            ims.append(h)
        ims[0].save(os.path.join(CAR, "bicho-%s.gif" % n.lower()), save_all=True, append_images=ims[1:], duration=130, loop=0)
    h = Image.new("RGB", (len(CLASES) * 18 * 5, 18 * 10))
    for k, c in enumerate(CLASES):
        i = Image.open(os.path.join(CAR, "bicho-%s.gif" % c[0].lower()))
        for p in range(min(2, i.n_frames)):
            i.seek(p)
            h.paste(i.convert("RGB"), (k * 90, p * 90))
    if "ver" in sys.argv:
        h.save("work/b.png")


def hoja_sprites():
    from maquina import ROM
    e = 3
    h = Image.new("RGB", (10 * 18 * e, 6 * 18 * e), (16, 16, 24))
    for k in range(51):
        _sprite(ROM, k * 4, 15, h, (k % 10 * 18 + 1) * e, (k // 10 * 18 + 1) * e, e)
    h.save(os.path.join(CAR, "sprites.png"))


def sonidos():
    """Una partida de verdad, sin bichos (se pone a cero cuantos puede haber a la vez), y cada ruido se pide como lo pide el juego."""
    def limpia(nivel=1):
        p = J.Partida(nivel)
        m = p.m
        m.mem[0xC2B1] = m.mem[0xC2AE] = 0
        for k in range(7):
            m.mem[0xC29E + k] = 0xF6
        for k in range(21):
            m.mem[0xC222 + 4 * k + 1], m.mem[0xC222 + 4 * k + 3] = 0xF6, 0
        m.cuadros(60)
        m.sonidos()
        return m

    def pide(nombre, donde, que, n, nivel=1):
        m = limpia(nivel)

        def corre():
            m.cuadros(3)
            for a, v in zip(donde, que):
                m.mem[a] = v
            m.cuadros(n)
        graba(m, nombre, corre)

    def tecla(nombre, t, n):
        m = limpia()

        def corre():
            m.cuadros(3)
            m.pulsa(t)
            m.cuadros(6)
            m.pulsa()
            m.cuadros(n)
        graba(m, nombre, corre)

    tecla("disparo", "espacio", 40)
    tecla("calle", "abajo", 20)
    V, R = (0xC2BF, 0xC2C0), (0xC2C2, 0xC2C3)
    pide("sale", V, (0x5F, 0x90), 25)
    pide("rebota", V, (0x58, 0x90), 20)
    pide("flecha", R, (0x73, 0x90), 35)
    pide("tanque", V, (0x4B, 0x90), 30)
    pide("premio", (0xC2C6,), (0x51,), 95)
    NAVE = (0xC2B2, 0xC2B4, 0xC2B3)
    pide("explota", NAVE, (0xFF, 5, 0x46), 110)
    pide("fin", NAVE + (0xC2C9,), (0xFF, 5, 0x46, 0), 420)
    pide("nivel", (0xC2C8,), (0,), 60)
    pide("nivel8", (0xC2C8,), (0,), 60, 8)


if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in (sys.argv[3:] or ["portada", "demo", "ceros", "jugadas", "rayas", "bichos", "hoja_sprites", "sonidos"]):
        globals()[f]()
