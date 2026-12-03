# Portafolio del semestre — AUY1102 Ciclo de Vida del Software

**Estudiante:** Carolina Bórquez
**Asignatura:** AUY1102 — Ciclo de Vida del Software I
**Evaluación:** Examen Transversal

## Presentación

Este repositorio reúne las cinco prácticas del semestre. Cada una está contada como un **cómic**: un recorrido por el problema, las decisiones técnicas, el error que apareció y cómo se resolvió. La idea es que cualquier lector —técnico o no— entienda qué se hizo y por qué, y que cada afirmación se pueda verificar con las evidencias adjuntas.

El eje del semestre fue el ciclo de vida del software: desde las pruebas unitarias de un sistema real (BiblioTech), pasando por la refactorización de infraestructura como código (OmniRetail), la automatización con un pipeline de cuatro puertas, la medición con métricas DORA y, finalmente, la seguridad integrada en el pipeline.

## Índice de prácticas

| # | Práctica | Qué demuestra | Cómic | Evidencias |
|---|---|---|---|---|
| 01 | [Evaluación 2 — Pruebas unitarias](01-evaluacion-2/README.md) | Pruebas unitarias, límites y regresión sobre un sistema real | [cómic](01-evaluacion-2/comic/) | [evidencias](01-evaluacion-2/evidencias/) |
| 02 | [Evaluación 3 — Refactorización Terraform](02-evaluacion-3/README.md) | Infraestructura como código: tipos complejos, iteración y condicionales | [cómic](02-evaluacion-3/comic/) | [evidencias](02-evaluacion-3/evidencias/) |
| 03 | [Pipeline con GitHub Actions](03-pipeline-github-actions/README.md) | Automatización: cuatro puertas de calidad en cada push | [cómic](03-pipeline-github-actions/comic/) | [evidencias](03-pipeline-github-actions/evidencias/) |
| 04 | [Métricas DORA](04-metricas-dora/README.md) | Medición: frecuencia de despliegue, lead time, fallos y recuperación | [cómic](04-metricas-dora/comic/) | [evidencias](04-metricas-dora/evidencias/) |
| 05 | [Seguridad en el pipeline](05-seguridad/README.md) | Prevención: CodeQL, Dependabot y escaneo de secretos | [cómic](05-seguridad/comic/) | [evidencias](05-seguridad/evidencias/) |

## Cómo está organizado

```
AUY1102-Portafolio-BorquezCarolina/
├── README.md                  ← portada e índice
├── 01-evaluacion-2/           ← README + cómic + evidencias de cada práctica
├── 02-evaluacion-3/
├── 03-pipeline-github-actions/
├── 04-metricas-dora/
└── 05-seguridad/
```

Cada carpeta contiene:

- **README.md**: qué se hizo, en pocas líneas, con los enlaces al código y a las capturas.
- **comic/**: el cómic de 6 a 8 viñetas, en PDF y en imágenes.
- **evidencias/**: el código, los registros y las capturas que respaldan cada viñeta.

## Historial de versiones

El trabajo se desarrolló con una rama por práctica y se fusionó a `main` mediante pull request. La versión final está marcada con el tag `v1.0.0`.

| Versión | Contenido |
|---|---|
| v1.0.0 | Portafolio completo: cinco prácticas con sus cómics y evidencias |
