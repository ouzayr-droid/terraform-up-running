// le langage de configuration utilisé est HCL (HashiCorp Configuration Language)

provider "aws" {
  region = "eu-north-1"
}

// ami c'est l'image de la machine 
// On peut créer notre propre image (avec Docker par exemple) et l'utiliser pour créer des instances EC2.
resource "aws_instance" "nova"{
  ami          = "ami-056335ec4a8783947"
  instance_type = "t3.micro"
}