# Práctica 04 — Métricas DORA

**Cómic:** [comic-04.pdf](comic/comic-04.pdf) · **Evidencias:** [evidencias/](evidencias/) · **Registros:** [evidencias/registros/](evidencias/registros/)

## Qué se hizo

Se midió el desempeño de entrega del propio portafolio con las cuatro métricas DORA, usando como fuente el historial real de ejecuciones del workflow `Puertas de calidad` (`.github/workflows/calidad.yml`) del 3 de diciembre de 2026. No se inventó ningún dato: cada cifra sale de los timestamps de la API de GitHub y los enlaces a cada ejecución quedan en `evidencias/registros/despliegues.csv`.

## Las cuatro métricas (ventana 2026-12-03T00:00:00Z → 2026-12-04T00:00:00Z)

| Métrica | Cálculo | Resultado |
|---|---|---|
| Frecuencia de despliegue | 2 publicaciones efectivas en `main` / 1 día | **2 por día** |
| Lead time de cambios (promedio) | (26 s + 28 s) / 2 | **0,45 min (27 s)** |
| Tasa de falla de cambios | 0 publicaciones con incidente / 2 publicaciones × 100 | **0 %** |
| Tiempo de recuperación | 22:30:22Z (run rojo #2) → 22:32:19Z (run verde #3) | **1,95 min (117 s)** |

## Lectura honesta del nivel

El lead time (27 s) y la recuperación (117 s) están en rango **élite** según DORA. Pero la muestra son **dos publicaciones en un día**: con esa base no se puede afirmar que el equipo "es élite", solo que *estas dos entregas* lo fueron. Se declara como evidencia de método, no como comparación de desempeño sostenido. En las 6 ejecuciones del día hubo 1 falla (16,7 % de las ejecuciones), atrapada antes de fusionar a `main`.

## El error y la corrección

El run **#2** se puso en rojo a propósito (`E501 line too long`), y el **#3** volvió a verde tras corregir el código: **117 s** entre el cierre del run fallido y el cierre del run corregido. Ese intervalo es el que se reporta como tiempo de recuperación, porque es el único incidente observado con corrección real.

## Acción de mejora

La métrica más débil es la **frecuencia de despliegue**: dos publicaciones concentradas en 15 minutos del mismo día. Acción concreta: publicar por cada práctica fusionada (una release por PR) y volver a medir la ventana completa del semestre; el efecto se comprueba repitiendo esta misma tabla con el historial de 30 días.

## Archivos

| Archivo | Qué contiene |
|---|---|
| `comic/comic-04.pdf` | el cómic de 2 páginas (8 viñetas) |
| `comic/pag1.png`, `pag2.png` | las páginas como imagen |
| `comic/comic-04.html` | la fuente editable del cómic |
| `evidencias/registros/despliegues.csv` | las 6 ejecuciones con commit, publicación, lead time y enlace |
| `evidencias/registros/metricas-dora.md` | la tabla de métricas con la operación y la ventana |
| `evidencias/capturas/` | historial de ejecuciones, run verde en main y run rojo |
