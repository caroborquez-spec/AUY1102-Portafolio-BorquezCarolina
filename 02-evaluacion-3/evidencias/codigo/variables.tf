# ------------------------------------------------------------------------------
# Variables de entrada - OmniRetail SpA
# La configuración de las dos aplicaciones vive en un único map(object({...}))
# en lugar de decenas de variables planas como en el código legado.
# ------------------------------------------------------------------------------

variable "alumno_iniciales" {
  type        = string
  description = "Iniciales del estudiante (primer nombre y primer apellido)"
  default     = "cb"

  validation {
    condition     = can(regex("^[a-z]{2,4}$", var.alumno_iniciales))
    error_message = "Las iniciales deben tener entre 2 y 4 letras minusculas, por ejemplo: cb."
  }
}

variable "region" {
  type        = string
  description = "Region de AWS donde se despliega la infraestructura"
  default     = "us-west-2"
}

variable "ambiente" {
  type        = string
  description = "Ambiente de despliegue: dev o prod (controla dimensionamiento y feature flags)"
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.ambiente)
    error_message = "El ambiente debe ser dev o prod."
  }
}

variable "habilitar_balanceador" {
  type        = bool
  description = "Feature flag: crea o no los balanceadores de carga ELB"
  default     = true
}

variable "ami_id" {
  type        = string
  description = "AMI de Amazon Linux 2023. Si queda vacia se detecta automaticamente con un data source"
  default     = ""
}

variable "aplicaciones" {
  description = "Definicion de las aplicaciones: instancias, disco, base de datos y bucket"
  type = map(object({
    descripcion       = string
    instance_count    = number
    instance_type     = string
    ebs_size          = number
    db_engine         = string
    db_engine_version = string
    db_class          = string
    db_name           = string
    db_user           = string
    puerto_app        = number
    puerto_db         = number
    crear_bucket      = bool
  }))

  default = {
    app1 = {
      descripcion       = "Portal Transaccional de Ventas Web (Core E-Commerce)"
      instance_count    = 3
      instance_type     = "t3.medium"
      ebs_size          = 50
      db_engine         = "postgres"
      db_engine_version = "15"
      db_class          = "db.t3.micro"
      db_name           = "omniretaildb"
      db_user           = "omniadmin"
      puerto_app        = 80
      puerto_db         = 5432
      crear_bucket      = true
    }
    app2 = {
      descripcion       = "Sistema de Gestion de Inventario, Proveedores y Bodega"
      instance_count    = 2
      instance_type     = "t3.xlarge"
      ebs_size          = 150
      db_engine         = "mysql"
      db_engine_version = "8.0"
      db_class          = "db.t3.micro"
      db_name           = "omniretaildb"
      db_user           = "admin"
      puerto_app        = 80
      puerto_db         = 3306
      crear_bucket      = false
    }
  }
}

variable "db_passwords" {
  type        = map(string)
  description = <<-EOT
    Contrasenas de las bases de datos por aplicacion. NO tienen valor por defecto a proposito:
    se entregan en tiempo de ejecucion mediante un archivo terraform.tfvars local (no versionado),
    la variable de entorno TF_VAR_db_passwords o -var-file. Ver README.md del proyecto.
  EOT
  sensitive   = true
}

variable "cidr_administracion" {
  type        = string
  description = "CIDR /32 del administrador autorizado a conectarse a las bases (vacio = sin acceso externo)"
  default     = ""
}
