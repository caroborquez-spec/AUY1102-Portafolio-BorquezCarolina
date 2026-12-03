"""Pruebas de calcular_fecha_devolucion() (Parte 2C, TDD).

Estas dos pruebas son el punto de partida. Escriban las demás ANTES
de implementar la función en bibliotech/prestamos.py.
"""
from datetime import date
import pytest

from bibliotech.prestamos import calcular_fecha_devolucion


def test_estudiante_devuelve_en_7_dias():
    # lunes 5 de octubre de 2026 + 7 días = lunes 12 de octubre
    assert calcular_fecha_devolucion(date(2026, 10, 5), "estudiante") == date(2026, 10, 12)


def test_docente_devuelve_en_14_dias():
    # lunes 5 de octubre de 2026 + 14 días = lunes 19 de octubre
    assert calcular_fecha_devolucion(date(2026, 10, 5), "docente") == date(2026, 10, 19)


# ---------- PARTE 2C: escriban sus pruebas aquí ----------


def test_fecha_devolucion_si_cae_sabado_pasa_a_lunes():
    # Lunes 5 de octubre + 5 días = sábado 10 de octubre.
    assert calcular_fecha_devolucion(
        date(2026, 10, 5), "estudiante"
    ) == date(2026, 10, 12)


def test_fecha_devolucion_si_cae_domingo_pasa_a_lunes():
    # Lunes 5 de octubre + 6 días = domingo 11 de octubre.
    assert calcular_fecha_devolucion(
        date(2026, 10, 5), "estudiante"
    ) == date(2026, 10, 12)


def test_tipo_usuario_no_valido_lanza_value_error():
    with pytest.raises(ValueError):
        calcular_fecha_devolucion(date(2026, 10, 5), "visitante")


# ---- Pruebas agregadas: cubren los dos casos de fin de semana que exige la pauta ----
# Un prestamo hecho en sabado vence el sabado siguiente y debe moverse al lunes.
def test_vencimiento_que_cae_sabado_se_mueve_al_lunes_siguiente():
    # Sabado 3 de octubre de 2026 + 7 dias = sabado 10 de octubre -> lunes 12.
    assert calcular_fecha_devolucion(
        date(2026, 10, 3), "estudiante"
    ) == date(2026, 10, 12)


# Un prestamo hecho en domingo vence el domingo siguiente y debe moverse al lunes.
def test_vencimiento_que_cae_domingo_se_mueve_al_lunes_siguiente():
    # Domingo 4 de octubre de 2026 + 7 dias = domingo 11 de octubre -> lunes 12.
    assert calcular_fecha_devolucion(
        date(2026, 10, 4), "estudiante"
    ) == date(2026, 10, 12)
