# RDS rechaza /, ', ", @ y espacios en la contraseña del admin,
# por eso el set de caracteres especiales queda restringido.
resource "random_password" "db_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

resource "aws_db_instance" "main" {
  identifier     = "${var.project_name}-db"
  engine         = "sqlserver-ex"
  engine_version = "15.00"
  instance_class = var.rds_instance_class

  allocated_storage = 20 # máximo cubierto por el free tier de RDS
  storage_type       = "gp2"
  license_model       = "license-included"

  username = var.db_username
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false
  multi_az                = false

  skip_final_snapshot = true
  deletion_protection = false
  apply_immediately    = true

  tags = {
    Name = "${var.project_name}-db"
  }
}
