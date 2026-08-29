output "backend_public_ip" {
  description = "IP publica del EC2 del backend"
  value       = aws_instance.backend.public_ip
}

output "backend_public_dns" {
  description = "DNS publico del EC2 del backend"
  value       = aws_instance.backend.public_dns
}

output "rds_endpoint" {
  description = "Endpoint de conexion a RDS (solo alcanzable desde el EC2)"
  value       = aws_db_instance.main.address
}

output "frontend_url" {
  description = "URL publica del frontend servido por CloudFront"
  value       = "https://${aws_cloudfront_distribution.frontend.domain_name}"
}

output "frontend_bucket_name" {
  description = "Nombre del bucket S3 donde se sube el build del frontend"
  value       = aws_s3_bucket.frontend.bucket
}

output "db_password" {
  description = "Contraseña generada para el usuario administrador de RDS. Marcada como sensitive: no se imprime en plan/apply, pídela con 'terraform output db_password'"
  value       = random_password.db_password.result
  sensitive   = true
}
