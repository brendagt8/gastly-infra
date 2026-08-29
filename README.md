# gastly-infra

Terraform para desplegar Gastly en AWS al menor costo posible, dentro del free tier siempre que se pueda.

## Arquitectura

- **EC2** (`t3.micro`, subred pública) — corre el backend (`Gastly.Api`). Salida a internet gratis por default (necesaria para llamar a la API de Google), sin SSH abierto — administración vía **SSM Session Manager**.
- **RDS SQL Server Express** (`db.t3.micro`, subred privada) — no accesible desde internet, solo desde el security group del EC2. La contraseña del administrador la genera Terraform (`random_password`), no se escribe en ningún lado.
- **Parameter Store** (SecureString) — guarda `Jwt:SigningKey`, `Gmail:ClientSecret` y el connection string. Mismo cifrado que Secrets Manager, sin el costo mensual por secreto.
- **S3 + CloudFront** — hosting del frontend estático (build de `gastly-app/web`).
- Sin NAT Gateway ni Load Balancer — son los dos costos fijos más comunes que se pueden evitar a esta escala.

## Uso

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

No hay variables obligatorias — todo tiene default, incluida la contraseña de RDS (se genera sola). `terraform.tfvars.example` solo hace falta si quieres cambiar algún default (región, tipo de instancia, etc.).

## Después del `apply`

1. **Ver la contraseña generada de RDS** (queda marcada `sensitive`, no aparece sola en el output del `apply`):
   ```bash
   terraform output db_password
   ```

2. **Valores reales de los secretos**: los parámetros de SSM se crean con un valor placeholder. Ponles el valor real (no vía Terraform, para no dejarlo en el `.tfstate` en texto plano más de lo necesario):
   ```bash
   aws ssm put-parameter --name "/gastly/Jwt__SigningKey" --value "..." --type SecureString --overwrite
   aws ssm put-parameter --name "/gastly/Gmail__ClientSecret" --value "..." --type SecureString --overwrite
   ```

3. **Crear la base de datos**: RDS para SQL Server no crea una base inicial como Postgres/MySQL. Desde el EC2 (o cualquier máquina con acceso a la subred privada), corre las migraciones existentes apuntando al `rds_endpoint` de los outputs (usa la contraseña del paso 1):
   ```bash
   dotnet ef database update --connection "Server=<rds_endpoint>,1433;Database=GastlyDB;User Id=gastlyadmin;Password=<db_password>;TrustServerCertificate=True;"
   ```

4. **Certificado TLS**: hace falta un dominio apuntando al `backend_public_ip`/`backend_public_dns` antes de poder emitir el certificado. Una vez que el DNS resuelva:
   ```bash
   sudo dnf install -y certbot python3-certbot-nginx
   sudo certbot --nginx -d tu-dominio.com
   ```

5. **Frontend**: sube el build de `gastly-app/web` (`npm run build`) al bucket de `frontend_bucket_name`:
   ```bash
   aws s3 sync dist/ s3://<frontend_bucket_name> --delete
   ```

## Apagar todo (para no gastar créditos cuando no se use)

```bash
terraform destroy
```

Con `skip_final_snapshot` y `deletion_protection = false`, el `destroy` no queda bloqueado esperando confirmación manual.
