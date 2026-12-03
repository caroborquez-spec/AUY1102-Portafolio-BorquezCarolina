# ------------------------------------------------------------------------------
# Locals: perfiles por ambiente, etiquetas normalizadas y resolucion de zonas.
# Aqui se concentran las funciones nativas (lower, join, format, element, lookup).
# ------------------------------------------------------------------------------

# La AMI se resuelve sola: si el usuario no la pasa, se busca la ultima de Amazon Linux 2023
# Zonas de disponibilidad obtenidas dinamicamente (no se escriben a mano)
data "aws_availability_zones" "disponibles" {
  state = "available"
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

locals {
  # Condicional: usa la AMI entregada por variable o la detectada automaticamente
  ami = var.ami_id != "" ? var.ami_id : data.aws_ami.al2023.id

  # Perfil de dimensionamiento por ambiente: el mismo codigo sirve para dev y prod
  perfiles = {
    dev = {
      instance_type_app1 = "t3.micro"
      instance_type_app2 = "t3.micro"
      db_class           = "db.t3.micro"
      multi_az           = false
      dias_respaldo      = 0
      disco_app1         = 8
      disco_app2         = 8
      sufijo             = "DEVELOP"
    }
    prod = {
      instance_type_app1 = "t3.medium"
      instance_type_app2 = "t3.xlarge"
      db_class           = "db.t3.small"
      multi_az           = true
      dias_respaldo      = 7
      disco_app1         = 50
      disco_app2         = 150
      sufijo             = "PRODUCTION"
    }
  }

  # lookup(): si el ambiente no existe, cae en dev (busqueda segura con default)
  perfil = lookup(local.perfiles, var.ambiente, local.perfiles["dev"])

  # join() + lower(): prefijo comun para todos los nombres de recursos
  prefijo = lower(join("-", ["omniretail", var.ambiente, var.alumno_iniciales]))

  # merge() + format(): etiquetas empresariales estandarizadas
  tags_comunes = merge(
    {
      Proyecto   = "OmniRetail"
      Ambiente   = local.perfil.sufijo
      Estudiante = upper(var.alumno_iniciales)
      ManagedBy  = "Terraform"
    },
    {
      CostCenter = format("CC-%s-%s", local.perfil.sufijo, upper(var.alumno_iniciales))
    }
  )

  # Aplicaciones finales: la definicion base (variables) se enriquece con el perfil
  # del ambiente. lookup() evita errores si una clave no existe en el perfil.
  apps = {
    for nombre, app in var.aplicaciones : nombre => merge(app, {
      instance_type = lookup(local.perfil, "instance_type_${nombre}", app.instance_type)
      ebs_size      = lookup(local.perfil, "disco_${nombre}", app.ebs_size)
      db_class      = local.perfil.db_class
      multi_az      = local.perfil.multi_az
      dias_respaldo = local.perfil.dias_respaldo
      bucket        = format("omniretail-assets-%s-%s", nombre, var.alumno_iniciales)
      nombre_sg     = format("%s-sg-%s", local.prefijo, nombre)
      nombre_elb    = format("omniretail-%s-%s-%s", var.ambiente, nombre, var.alumno_iniciales)
    })
  }

  # Zonas tomadas del data source y repartidas con element()
  zonas = slice(data.aws_availability_zones.disponibles.names, 0,
  min(3, length(data.aws_availability_zones.disponibles.names)))

  # Instancias aplanadas: una entrada por servidor. merge([...]...) combina
  # los mapas de cada aplicacion en un unico mapa para el for_each.
  instancias = merge([
    for nombre_app, app in local.apps : {
      for i in range(app.instance_count) : "${nombre_app}-${i + 1}" => {
        app        = nombre_app
        indice     = i
        nombre     = format("omniretail-%s-server-%s-%d", nombre_app, var.alumno_iniciales, i + 1)
        zona       = element(local.zonas, i)
        tipo       = app.instance_type
        disco      = app.ebs_size
        puerto_app = app.puerto_app
      }
    }
  ]...)
}
