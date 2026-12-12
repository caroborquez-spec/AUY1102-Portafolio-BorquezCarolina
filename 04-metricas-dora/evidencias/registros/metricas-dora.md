# Registro y cálculo de métricas DORA

**Repositorio:** AUY1102-Portafolio-BorquezCarolina
**Fuente de datos:** pestaña Actions del repositorio, workflow "Puertas de calidad", ejecuciones del 2026-12-03.
**Ventana UTC:** inicio 2026-12-03T00:00:00Z · fin 2026-12-04T00:00:00Z (1 día).

## Publicaciones registradas

| Run | Commit | Hora del commit (UTC) | Hora de publicación (UTC) | Lead time (min) | Rama | ¿Incidente? |
|---|---|---|---|---|---|---|
| 1 | da89de1 | 22:27:24 | 22:28:29 | 1,08 | practica-03 | No |
| 2 | e641ce2 | 22:29:54 | 22:30:22 | 0,47 | practica-03 | **Sí (rojo)** |
| 3 | 19fddb4 | 22:31:40 | 22:32:19 | 0,65 | practica-03 | No |
| 4 | acb6411 | 22:35:19 | 22:36:00 | 0,68 | practica-03 | No |
| 5 | 09f9467 | 22:35:26 | 22:35:52 | 0,43 | **main** | No |
| 6 | 601dcdd | 22:35:39 | 22:36:07 | 0,47 | **main** | No |

Se cuentan como publicaciones efectivas las dos ejecuciones exitosas sobre `main` (run 5 y run 6), porque son las que dejan el estado del portafolio publicado.

## Cálculos

| Métrica | Operación | Resultado |
|---|---|---|
| Frecuencia de despliegue | 2 publicaciones ÷ 1 día | **2 por día** |
| Lead time promedio | (26 s + 28 s) ÷ 2 = 27 s | **0,45 min** |
| Tasa de falla de cambios | (0 ÷ 2) × 100 | **0 %** |
| Tasa de falla de ejecuciones | (1 ÷ 6) × 100 | 16,7 % |
| Tiempo de recuperación | 22:32:19 − 22:30:22 | **117 s = 1,95 min** |

## Nivel alcanzado y por qué

- **Lead time 27 s** → rango élite (menos de una hora).
- **Recuperación 117 s** → rango élite (menos de una hora).
- **Frecuencia 2/día** → rango medio/bajo, pero concentrada: las dos publicaciones ocurrieron en el mismo bloque de 15 minutos.
- **Tasa de falla 0 %** sobre `main` describe solo lo observado; la falla real del día (run 2) se atrapó en la rama antes de fusionar.

**Conclusión:** con dos publicaciones no se clasifica al equipo, se describe una muestra. La acción de mejora es publicar una release por práctica y volver a medir sobre una ventana de 30 días.
