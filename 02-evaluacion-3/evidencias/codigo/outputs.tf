# ------------------------------------------------------------------------------
# Salidas defensivas: expresiones for y condicionales para que el codigo no falle
# cuando un componente no se despliega (por ejemplo, sin balanceadores).
# ------------------------------------------------------------------------------

output "resumen_despliegue" {
  description = "Resumen del ambiente desplegado"
  value = {
    ambiente         = var.ambiente
    perfil           = local.perfil.sufijo
    total_servidores = length(local.instancias)
    balanceadores    = length(aws_elb.app)
    bases_de_datos   = length(aws_db_instance.app)
  }
}

output "servidores_web" {
  description = "Servidores desplegados con su zona y URL"
  value = [
    for clave, servidor in aws_instance.servidor : {
      clave  = clave
      nombre = servidor.tags["Name"]
      zona   = servidor.availability_zone
      ip     = servidor.public_ip
      url    = format("http://%s", servidor.public_ip)
    }
  ]
}

output "urls_balanceadores" {
  description = "DNS de los balanceadores (vacio si el feature flag esta apagado)"
  value = var.habilitar_balanceador ? {
    for nombre, elb in aws_elb.app : nombre => format("http://%s", elb.dns_name)
  } : {}
}

output "endpoints_bases_de_datos" {
  description = "Endpoints de las bases de datos (sin credenciales)"
  value = {
    for nombre, db in aws_db_instance.app : nombre => format("%s:%d/%s", db.address, db.port, db.db_name)
  }
}

output "urls_buckets" {
  description = "URL de los buckets S3 creados"
  value = [
    for nombre, bucket in aws_s3_bucket.assets :
    format("https://%s.s3.%s.amazonaws.com", bucket.bucket, var.region)
  ]
}

output "ips_publicas" {
  description = "Lista plana de IP publicas (expresion splat sobre el mapa)"
  value       = [for servidor in aws_instance.servidor : servidor.public_ip]
}
