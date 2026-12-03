# Práctica 01 — Pruebas unitarias

**Cómic:** [comic-01.pdf](comic/comic-01.pdf) · **Evidencias:** [evidencias/](evidencias/) · **Código:** [evidencias/codigo/](evidencias/codigo/)

## Qué se hizo

Sobre el sistema **BiblioTech** (biblioteca: catálogo, préstamos, usuarios y multas) se escribió una suite de pruebas unitarias que vigila las reglas de negocio que no se pueden romper:

- la multa por cada día de atraso,
- el tope máximo de $10.000,
- los dos días de gracia para docentes,
- el rechazo de días negativos,
- y las fechas de devolución (incluidos los fines de semana).

Después se ejecutaron **cuatro puertas de calidad**: `pytest`, `flake8`, `bandit` y `pip-audit`.

## Resultado real

| Puerta | Herramienta | Resultado |
|---|---|---|
| 1 | `pytest -q` | **30 passed** |
| 2 | `flake8 --count` | **0** hallazgos |
| 3 | `bandit -r bibliotech` | **No issues identified** |
| 4 | `pip-audit -r requirements.txt` | **No known vulnerabilities found** |

## El error y la corrección

Para comprobar que la suite realmente protege, se cambió a propósito la regla de gracia de 2 a 3 días:

```
30 passed  →  2 failed, 28 passed  →  30 passed (código restaurado)
```

Las dos pruebas que fallaron señalaban exactamente el problema: `assert 1000 == 1500` y `assert 0 == 500`. **La corrección se hizo en el código, nunca en la prueba.**

## Archivos

| Archivo | Qué contiene |
|---|---|
| `comic/comic-01.pdf` | el cómic de 2 páginas (7 viñetas) |
| `comic/pag1.png`, `pag2.png` | las mismas páginas como imagen |
| `comic/comic-01.html` | la fuente editable del cómic |
| `evidencias/capturas/` | las capturas reales de consola (4 puertas y rojo→verde) |
| `evidencias/registros/` | los registros de cada puerta y el resumen de la suite |
| `evidencias/codigo/` | los tests, la configuración de flake8 y el workflow |
