// le langage de configuration utilisé est HCL (HashiCorp Configuration Language)

provider "aws" {
  region = "us-east-2"
}

variable "server_port" {
  description = "The port the server will use for HTTP requests"
  type        = number
}

// ami c'est l'image de la machine 
// On peut créer notre propre image (avec Docker par exemple) et l'utiliser pour créer des instances EC2.
resource "aws_instance" "nova"{
  ami          = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.instance.id]

  user_data = <<-EOF
              #!/bin/bash

              echo "Hello, World" > index.html
              nohup busybox httpd -f -p ${var.server_port} &
              EOF

  tags = {
    Name = "terraform-nova"
  }
}

resource "aws_security_group" "instance" {
  name = "terraform-nova"

  ingress {
    from_port   = var.server_port
    to_port     = var.server_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

// variable de sortie pour afficher l'adresse IP publique de l'instance EC2 créée
output "public_ip" {
  value       = aws_instance.nova.public_ip
  description = "The public IP address of the web server"
}