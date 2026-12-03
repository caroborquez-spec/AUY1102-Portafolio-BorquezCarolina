# Práctica 02 — Infraestructura como código (OmniRetail)

**Cómic:** [comic-02.pdf](comic/comic-02.pdf) · **Evidencias:** [evidencias/](evidencias/) · **Código:** [evidencias/codigo/](evidencias/codigo/)

## Qué se hizo

Se reescribió la infraestructura de **OmniRetail** (comercio electrónico con dos aplicaciones: app1 y app2) en cinco archivos Terraform canónicos, reemplazando el código original de 130 líneas duplicadas:

- `providers.tf` — provider AWS fijado y etiquetas por defecto.
- `variables.tf` — variables tipadas con validación; las contraseñas son `sensitive` y sin valor por defecto.
- `locals.tf` — un `map(object)` con las dos aplicaciones, funciones (`format`, `join`, `lookup`, `merge`, `element`, `slice`) y los dos perfiles de dimensionamiento.
- `main.tf` — EC2, RDS, Security Groups, ELB y S3 con `for_each` y condicionales.
- `outputs.tf` — endpoints, IP públicas y resumen del despliegue.

## Los dos ambientes desde el mismo código

| Recurso | dev | prod |
|---|---|---|
| Instancias | t3.micro, disco 8 GB | t3.medium / t3.xlarge, disco 50 / 150 GB |
| RDS | db.t3.micro, sin multi_az | db.t3.small, multi_az |
| Respaldo | 0 días | 7 días |
| Plan | **12 to add, 7 to change** | **14 to add, 5 to change, 2 to destroy** |

## Verificación real

| Comprobación | Resultado |
|---|---|
| `terraform fmt -check -recursive` | sin diferencias |
| `terraform validate` | **Success! The configuration is valid.** |
| `terraform plan -var="ambiente=dev"` | 12 recursos por crear |
| `terraform plan -var="ambiente=prod"` | 14 recursos por crear |
| `terraform show` (apply real) | **7 recursos administrados** |

## El error y la corrección

El plan prometía 12 recursos, pero el `apply` se detuvo al crear el cuarto volumen EBS:

```
Error: creating EC2 Instance: ... 403 UnauthorizedOperation
not authorized to perform: ec2:RunInstances on resource: ...volume/*
with an explicit deny in an identity-based policy: .../Pvoclabs2
```

Quedaron **7 recursos** en el estado (3 EC2 + 2 RDS + 2 Security Groups). El bucket S3 se creó por CLI porque la SCP bloquea `s3:GetBucketObjectLockConfiguration`. **El informe se corrigió al estado real: 7 recursos, no 12.**

## Archivos

| Archivo | Qué contiene |
|---|---|
| `comic/comic-02.pdf` | el cómic de 2 páginas (8 viñetas) |
| `comic/pag1.png`, `pag2.png` | las páginas como imagen |
| `comic/comic-02.html` | la fuente editable |
| `evidencias/capturas/` | consola real de fmt/validate/planes y del plan vs. estado |
| `evidencias/registros/` | planes, apply, inventario AWS (EC2, RDS, SG, S3) |
| `evidencias/codigo/` | los cinco archivos `.tf` y el `terraform.tfvars.example` |
