data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "backend" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.ec2_instance_type
  subnet_id              = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  # La API se despliega como contenedor (la misma imagen que ya corre en
  # local), así que la instancia solo necesita Docker. nginx y el runtime de
  # .NET van dentro de las imágenes, no en el host.
  #
  # Aquí no se levanta ningún contenedor: el despliegue es un paso aparte,
  # apuntando la API al endpoint de RDS. Ver README.
  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail

    dnf update -y
    dnf install -y docker

    systemctl enable docker
    systemctl start docker

    # Permite usar docker sin sudo al entrar por SSM Session Manager.
    usermod -aG docker ec2-user
    usermod -aG docker ssm-user || true

    # El plugin de compose no viene en el paquete de dnf.
    mkdir -p /usr/local/lib/docker/cli-plugins
    curl -sSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64" \
      -o /usr/local/lib/docker/cli-plugins/docker-compose
    chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
  EOF

  # Cambiar el user_data no recrea la instancia por sí solo; esto lo fuerza,
  # que es lo que uno espera al modificar el script de arranque.
  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-backend"
  }
}
