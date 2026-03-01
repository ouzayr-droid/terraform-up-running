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

// cluster de ressources pour créer une instance EC2 et un groupe de sécurité associé
resource "aws_launch_configuration" "cluster_nova" {
  image_id      = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"
  security_groups = ["aws_security_group.instance.id"]

  user_data = <<-EOF
              #!/bin/bash
              echo "Hello, World" > index.html
              nohup busybox httpd -f -p ${var.server_port} &
              EOF
    
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "cluster_nova" {
  launch_configuration = aws_launch_configuration.cluster_nova.name
  vpc_zone_identifier  = data.aws_subnet_ids.default.ids

  min_size = 2  
  max_size = 10

  tag {
    key                 = "Name"
    value               = "terraform-asg-example"
    propagate_at_launch = true
  }
}

// Récupère les informations du VPC par défaut en interrogeant AWS. Cela nous permettra d'obtenir l'ID du VPC et de l'utiliser pour créer des ressources associées à ce VPC.
data "aws_vpc" "default" {
  default = true
}

// Récupère les IDs des sous-réseaux associés au VPC par défaut config précédente. Cela nous permettra d'utiliser ces sous-réseaux pour créer des ressources telles que des instances EC2 ou des groupes de sécurité qui doivent être associés à un sous-réseau spécifique dans le VPC.
data "aws_subnet_ids" "default" {
  vpc_id = data.aws_vpc.default.id
}