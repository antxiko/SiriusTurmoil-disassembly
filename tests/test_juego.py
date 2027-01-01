"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_empieza_en_cada_nivel(self):
        for n in (1, 6, 9):
            p = J.Partida(n)
            self.assertEqual((p.nivel(), p.faltan(), p.b(0xC2C9), p.b(0xC2C7)), (n, 25 * n, 4, 0))

    def test_el_nueve_se_repite_256_veces(self):
        """Se pone a cero lo que falta y se vacian las calles; lo demas lo hace el juego."""
        p = J.Partida(9)
        m, vueltas = p.m, 0
        while m.mem[0xC2AF] == 9 and vueltas < 300:
            m.mem[0xC2C8] = m.mem[0xC286] = m.mem[0xC2AE] = 0
            for k in range(7):
                m.mem[0xC29E + k] = 0xF6
            m.hasta(0x8CCB, tope=30)
            vueltas += 1
            m.cuadros(2)
            m.mem[0xC2CA] = m.mem[0xC2B2] = 0
            m.cuadros(2)
        self.assertEqual((vueltas, m.mem[0xC2AF], m.mem[0xC2D0]), (256, 6, 4))


if __name__ == "__main__":
    unittest.main()
