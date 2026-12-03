# ------------------------------------------------------------------------------
# Recursos de OmniRetail SpA - un bloque por tipo de recurso, iterado con for_each
# ------------------------------------------------------------------------------

# ------------------------------- Seguridad ------------------------------------
resource "aws_security_group" "app" {
  for_each = local.apps

  name        = each.value.nombre_sg
  description = format("Acceso HTTP y base de datos para %s", each.value.descripcion)

  ingress {
    description = "HTTP de los servidores web"
    from_port   = each.value.puerto_app
    to_port     = each.value.puerto_app
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags_comunes, { Name = each.value.nombre_sg })
}


# ---------------------- Seguridad de las bases de datos ------------------------
# Un security group por aplicacion que solo admite trafico desde los servidores
# de esa misma aplicacion (y, opcionalmente, desde un CIDR administrativo puntual).
resource "aws_security_group" "datos" {
  for_each = local.apps

  name        = format("%s-sg-datos-%s", local.prefijo, each.key)
  description = format("Acceso a la base de datos de %s solo desde sus servidores", each.key)

  ingress {
    description     = "Puerto de la base desde los servidores de la aplicacion"
    from_port       = each.value.puerto_db
    to_port         = each.value.puerto_db
    protocol        = "tcp"
    security_groups = [aws_security_group.app[each.key].id]
  }

  dynamic "ingress" {
    for_each = var.cidr_administracion == "" ? [] : [var.cidr_administracion]
    content {
      description = "Acceso administrativo puntual"
      from_port   = each.value.puerto_db
      to_port     = each.value.puerto_db
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags_comunes, { Name = format("%s-sg-datos-%s", local.prefijo, each.key) })
}

# ------------------------------- Cómputo --------------------------------------
resource "aws_instance" "servidor" {
  for_each = local.instancias

  ami                    = local.ami
  instance_type          = each.value.tipo
  availability_zone      = each.value.zona
  vpc_security_group_ids = [aws_security_group.app[each.value.app].id]

  root_block_device {
    volume_size = each.value.disco
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>OmniRetail - ${upper(each.value.app)} - Nodo ${each.value.indice + 1} - Ambiente ${upper(var.ambiente)} - Estudiante ${upper(var.alumno_iniciales)}</h1>" > /var/www/html/index.html
  EOF

  tags = merge(local.tags_comunes, {
    Name       = each.value.nombre
    Aplicacion = each.value.app
    Zona       = each.value.zona
  })
}

# ------------------------------- Datos ----------------------------------------
resource "aws_db_instance" "app" {
  for_each = local.apps

  identifier        = format("omniretail-%s-db-%s", each.key, var.alumno_iniciales)
  engine            = each.value.db_engine
  engine_version    = each.value.db_engine_version
  instance_class    = each.value.db_class
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = each.value.db_name
  username = each.value.db_user
  password = var.db_passwords[each.key]
  port     = each.value.puerto_db

  # Privada por defecto: solo se expone si se define un CIDR administrativo /32
  publicly_accessible     = var.cidr_administracion != "" ? true : false
  multi_az                = each.value.multi_az
  backup_retention_period = each.value.dias_respaldo
  skip_final_snapshot     = true
  apply_immediately       = true

  vpc_security_group_ids = [aws_security_group.datos[each.key].id]

  tags = merge(local.tags_comunes, {
    Name       = format("omniretail-%s-db-%s", each.key, var.alumno_iniciales)
    Aplicacion = each.key
  })
}

# ------------------------------- Almacenamiento -------------------------------
resource "aws_s3_bucket" "assets" {
  for_each = { for nombre, app in local.apps : nombre => app if app.crear_bucket }

  bucket = each.value.bucket

  tags = merge(local.tags_comunes, {
    Name       = each.value.bucket
    Aplicacion = each.key
  })
}

# El bucket mantiene bloqueadas las ACL (object_ownership BucketOwnerEnforced) y
# la lectura publica se concede con una bucket policy, que es la forma recomendada.
resource "aws_s3_bucket_public_access_block" "assets" {
  for_each = aws_s3_bucket.assets

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "assets" {
  for_each = aws_s3_bucket.assets
  bucket   = each.value.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "LecturaPublicaAssets"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${each.value.arn}/*"
    }]
  })

  depends_on = [aws_s3_bucket_public_access_block.assets]
}

resource "aws_s3_bucket_website_configuration" "assets" {
  for_each = aws_s3_bucket.assets
  bucket   = each.value.id

  index_document {
    suffix = "index.html"
  }
}

# Imagen real (diagrama de arquitectura) y portada del sitio, para validar el
# acceso publico por URL tal como pide la Etapa 3.
resource "aws_s3_object" "imagen" {
  for_each = aws_s3_bucket.assets

  bucket       = each.value.id
  key          = "arquitectura/omniretail-arquitectura.png"
  source       = "${path.module}/diagrama_omniretail_arquitectura.png"
  etag         = filemd5("${path.module}/diagrama_omniretail_arquitectura.png")
  content_type = "image/png"

  tags = merge(local.tags_comunes, { Name = format("%s-arquitectura", each.key) })
}

resource "aws_s3_object" "index" {
  for_each = aws_s3_bucket.assets

  bucket       = each.value.id
  key          = "index.html"
  content_type = "text/html"
  content = format(
    "<html><body style='font-family:Arial'><h1>OmniRetail SpA - %s</h1><p>Bucket de assets del ambiente %s - estudiante %s</p><img src='arquitectura/omniretail-arquitectura.png' width='900'></body></html>",
    upper(each.key), upper(var.ambiente), upper(var.alumno_iniciales)
  )

  tags = merge(local.tags_comunes, { Name = format("%s-index", each.key) })
}

# ------------------------------- Balanceadores --------------------------------
resource "aws_elb" "app" {
  for_each = var.habilitar_balanceador ? local.apps : {}

  name = each.value.nombre_elb

  availability_zones = [
    for i in range(each.value.instance_count) : element(local.zonas, i)
  ]

  listener {
    instance_port     = each.value.puerto_app
    instance_protocol = "HTTP"
    lb_port           = 80
    lb_protocol       = "HTTP"
  }

  health_check {
    target              = format("HTTP:%d/", each.value.puerto_app)
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  instances = [
    for clave, instancia in aws_instance.servidor : instancia.id
    if local.instancias[clave].app == each.key
  ]

  tags = merge(local.tags_comunes, {
    Name       = each.value.nombre_elb
    Aplicacion = each.key
  })
}

# ------------------------------- Objetos en S3 --------------------------------
# Una imagen real (diagrama de arquitectura) y el index del sitio, para validar
# el acceso público por URL tal como pide la Etapa 3.
