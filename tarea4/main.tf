#Configuracion del proveedor de AWS
provider "aws" {
  region = "us-east-1" #Region de AWS donde se desplegaran los recursos
}

# creamos el security group
resource "aws_security_group" "mi-sgdWindows-Deber" {

  name        = "mi-security-group-terraform-Windows-Deber"     # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-03ccd8a33c26962aa"                         # ID de la VPC donde se creara el security group 
  # reglas de entrada para RDP y HTTP
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # regla de salida para HTTP
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]

  }

}

#Declaracion de los recursos de AWS
resource "aws_instance" "mi_instancia_wd" {
  ami                    = "ami-0811910441a188063"                     #ID de la AMI que se utilizara para crear la instancia
  instance_type          = "t3.medium"                                 #Tipo de instancia
  key_name               = "mi-primera-llave-bf"                       #Nombre del par de claves que se utilizara para acceder a la instancia
  vpc_security_group_ids = [aws_security_group.mi-sgdWindows-Deber.id] # asociamos el security group a la instancia
  tags = {
    Name = "MiInstanciaTerraformWindows-Deber" #Etiqueta para identificar la instancia
  }
}
