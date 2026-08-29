variable "aws_region" {
  description = "Región de AWS donde se despliega todo"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefijo usado para nombrar los recursos"
  type        = string
  default     = "gastly"
}

variable "ec2_instance_type" {
  description = "Tipo de instancia EC2 para el backend (elegible para free tier)"
  type        = string
  default     = "t3.micro"
}

variable "rds_instance_class" {
  description = "Clase de instancia RDS (elegible para free tier)"
  type        = string
  default     = "db.t3.micro"
}

variable "db_username" {
  description = "Usuario administrador de RDS"
  type        = string
  default     = "gastlyadmin"
}

variable "db_password" {
  description = "Contraseña del administrador de RDS. No la pongas aquí: usa terraform.tfvars (gitignored) o la variable de entorno TF_VAR_db_password"
  type        = string
  sensitive   = true
}
