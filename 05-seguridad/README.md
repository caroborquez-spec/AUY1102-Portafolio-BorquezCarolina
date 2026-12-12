# Práctica 05 — Seguridad en el pipeline (Guía 3.2.4)

**Cómic:** [comic-05.pdf](comic/comic-05.pdf) · **Evidencias:** [evidencias/](evidencias/) · **Workflow:** [workflow/codeql.yml](workflow/codeql.yml)

## Qué se hizo

Se integró el análisis de seguridad al ciclo de vida con las tres piezas de la Guía 3.2.4, sobre mi fork del repositorio del curso (`AUY1102-Pipeline`):

| Guardián | Qué vigila | Dónde se configura |
|---|---|---|
| **CodeQL** | vulnerabilidades en el código (inyección, rutas inseguras, secretos hardcodeados) | `.github/workflows/codeql.yml` |
| **Dependabot** | dependencias con CVE conocidos y actualizaciones | `.github/dependabot.yml` + Settings → Advanced Security |
| **Secret scanning + push protection** | credenciales y tokens subidos por error | Settings → Advanced Security |

## Evidencia real

| Evidencia | Dato |
|---|---|
| Workflow de CodeQL en el repositorio | `.github/workflows/codeql.yml` (rama `master`) |
| Ejecución real del análisis | run **#1** "ci: configura analisis de seguridad con CodeQL" (commit `887fc40`) → **success**, 2026-11-13 23:48Z |
| Configuración de Dependabot | `.github/dependabot.yml` presente y versionado |
| Enlace a la ejecución | https://github.com/caroborquez-spec/AUY1102-Pipeline/actions/runs/43529703093 |

El análisis corre en cada push y en cada pull request hacia la rama principal: CodeQL no "rompe" el run cuando encuentra algo, publica el hallazgo como **alerta** en la pestaña Security para que alguien lo corrija. Ese es el punto de la práctica: el pipeline no reemplaza al revisor, le entrega la lista.

## El villano y cómo se detiene

El riesgo típico en este proyecto no es un ataque exótico: es una dependencia vieja con un CVE publicado, o un token pegado en un archivo de configuración "solo para probar". Las tres piezas cubren esos dos casos y dejan rastro auditable en cada ejecución.

- **Dependabot** abre el pull request de actualización con el aviso del CVE.
- **CodeQL** marca la línea exacta del patrón inseguro.
- **Secret scanning** bloquea el push antes de que el secreto llegue al historial (push protection); si ya entró, la corrección no es borrar el archivo: es **revocar** la credencial y rotarla.

## Por qué en el pipeline y no en producción

Porque el costo cambia de lugar. Un CVE detectado en el pull request cuesta un `npm update`; el mismo CVE explotado en producción cuesta un incidente, usuarios afectados y una recuperación que se mide en horas. Detectar temprano es más barato por definición, no por opinión.

## Acción pendiente declarada

La alerta real de Dependabot requiere que el servicio esté activo en **Settings → Advanced Security** del repositorio (Dependency graph viene activo por defecto; Dependabot alerts y Secret Protection se habilitan ahí). Queda registrado en este README como el paso que se ejecuta al abrir el repositorio, para que la captura de la alerta y su commit de corrección queden en `evidencias/capturas/`.

## Archivos

| Archivo | Qué contiene |
|---|---|
| `comic/comic-05.pdf` | el cómic de 2 páginas (8 viñetas) |
| `comic/pag1.png`, `pag2.png` | las páginas como imagen |
| `comic/comic-05.html` | la fuente editable |
| `workflow/codeql.yml` | el workflow de CodeQL adaptado a este portafolio |
| `evidencias/capturas/` | ejecución real de CodeQL, archivo del workflow y configuración de Dependabot |
| `evidencias/registros/registro-seguridad.md` | línea de tiempo y enlaces de cada verificación |
