# Guardados como SecureString: mismo cifrado (KMS) que Secrets Manager,
# sin el costo mensual por secreto. El valor real se pone después de
# aplicar (aws ssm put-parameter o desde la consola) — aquí solo se
# reserva el nombre del parámetro, "lifecycle.ignore_changes" evita que
# Terraform lo pise de vuelta al placeholder en el siguiente apply.
resource "aws_ssm_parameter" "jwt_signing_key" {
  name  = "/${var.project_name}/Jwt__SigningKey"
  type  = "SecureString"
  value = "reemplazar-despues-del-apply"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "gmail_client_secret" {
  name  = "/${var.project_name}/Gmail__ClientSecret"
  type  = "SecureString"
  value = "reemplazar-despues-del-apply"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "db_connection_string" {
  name  = "/${var.project_name}/ConnectionStrings__Default"
  type  = "SecureString"
  value = "Server=${aws_db_instance.main.address},1433;Database=GastlyDB;User Id=${var.db_username};Password=${random_password.db_password.result};TrustServerCertificate=True;"
}
