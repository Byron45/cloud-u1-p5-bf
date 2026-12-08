provider "aws" {
  region = "us-east-1"
}

// creamos el security group ELB
resource "aws_security_group" "mi-sg-elb" {

  name        = "mi-security-group-terraform-elb"               # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-0b84169fb60e13145"                         # ID de la VPC donde se creara el security group

//REGLAS DE ENTRADA
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  //REGLAS DE SALIDA
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "mi-sg-elb"
  }
}

// creamos el security group EC2
resource "aws_security_group" "mi-sg-ec2" {

  name        = "mi-security-group-terraform-ec2"               # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-0b84169fb60e13145"                         # ID de la VPC donde se creara el security group

  //REGLAS DE ENTRADA
  ingress {
    description     = "HTTP solo desde el ELB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.mi-sg-elb.id]
  }

  ingress {
    description = "SSH para administrar la instancia"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  //REGLAS DE SALIDA
  egress {
    description = "Permitir todo el trafico de salida"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "mi-sg-ec2"
  }
}

//Instancias EC2
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

data "aws_subnets" "mis-subredes" {
  filter {
    name   = "vpc-id"
    values = ["vpc-0b84169fb60e13145"]
  }
}

resource "aws_instance" "mi-ec2" {
  count = 3

  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t2.micro"
  subnet_id                   = element(data.aws_subnets.mis-subredes.ids, count.index)
  vpc_security_group_ids      = [aws_security_group.mi-sg-ec2.id]                       

  tags = {
    Name = "mi-ec2-terraform-${count.index + 1}"
  }
}

