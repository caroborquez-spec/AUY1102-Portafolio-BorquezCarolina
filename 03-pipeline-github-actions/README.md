# Práctica 03 — Pipeline de cuatro puertas

**Cómic:** [comic-03.pdf](comic/comic-03.pdf) · **Evidencias:** [evidencias/](evidencias/) · **Proyecto:** [proyecto/](proyecto/)

## Qué se hizo

Se automatizaron las cuatro puertas de calidad del proyecto **BiblioTech** en un workflow de **GitHub Actions** (`.github/workflows/calidad.yml`). El pipeline corre en cada push y en cada pull request, sobre Ubuntu con Python 3.12.

| Puerta | Herramienta | Qué vigila |
|---|---|---|
| 1 | `pytest` | que las 30 pruebas de negocio sigan pasando |
| 2 | `flake8` | estilo y líneas demasiado largas (máx. 100) |
| 3 | `bandit` | patrones inseguros en el código |
| 4 | `pip-audit` | vulnerabilidades conocidas en las dependencias |

## Ejecuciones reales

| Run | Estado | Duración | Qué pasó |
|---|---|---|---|
| #1 | Success | 29 s | primera puesta en marcha del workflow |
| #2 | **Failure** | 19 s | se agregó a propósito una línea de 156 caracteres: `E501 line too long (156 > 100)` en la puerta 2 |
| #3 | Success | 27 s | se corrigió el código y las cuatro puertas volvieron a verde |

La captura de `evidencias/capturas/run_verde_pasos.png` muestra el job con las cuatro puertas en verde; `run_rojo.png` muestra el run fallido que detuvo la puerta de estilo.

## Por qué se rompe a propósito

Un pipeline que nunca falló no está probado. El run #2 demuestra que la puerta 2 realmente detiene un cambio: si el estilo falla, el pull request queda bloqueado y el código no llega a `main`.

## Archivos

| Archivo | Qué contiene |
|---|---|
| `comic/comic-03.pdf` | el cómic de 2 páginas (8 viñetas) |
| `comic/comic-03.html` | la fuente editable |
| `evidencias/capturas/` | capturas reales de los runs en verde y en rojo |
| `evidencias/registros/workflow-calidad.yml` | el workflow tal como corre |
| `proyecto/` | el código del proyecto BiblioTech que ejecuta el pipeline |
