# Registro de la práctica de seguridad (Guía 3.2.4)

Repositorio de trabajo: **caroborquez-spec/AUY1102-Pipeline** (fork del repositorio del curso).

| Fecha (UTC) | Acción | Verificación |
|---|---|---|
| 2026-11-13 23:47 | push del workflow `.github/workflows/codeql.yml` a `master` | archivo visible en el repositorio |
| 2026-11-13 23:48 | ejecución del análisis CodeQL (run #1) | **success** · https://github.com/caroborquez-spec/AUY1102-Pipeline/actions/runs/43529703093 |
| — | `.github/dependabot.yml` versionado en el repositorio | archivo visible en el repositorio |
| pendiente | activar Dependabot alerts y Secret Protection en Settings → Advanced Security | captura de la alerta + commit de corrección |

## Notas de la guía que se aplicaron

- El workflow se dispara con `push` y con `pull_request` hacia la rama principal, y además admite `workflow_dispatch` para correrlo a mano.
- Los permisos del job son los mínimos: `security-events: write` es lo único que necesita para publicar resultados; el resto es lectura.
- `queries: security-extended` sube la sensibilidad del análisis respecto del paquete por defecto.
- Un secreto detectado por push protection **no se corrige borrando el archivo**: se revoca y se rota la credencial, porque el historial de Git conserva el valor.

## Qué se aprende de la práctica

1. La seguridad no es un paso final: es una puerta que corre en cada push.
2. Las alertas sin dueño no sirven; hay que asignarlas y cerrarlas con el commit que corrige.
3. El pipeline detecta; la persona decide. El código que llega a producción sigue pasando por una revisión humana.
