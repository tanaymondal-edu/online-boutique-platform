data "aws_vpc" "default"{
    default=true
}
data "aws_ami" "ubuntu"{
    most_recent=true
    owners= ["099720109477"]

    filter{
        name="name"
        values=["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"]

    }
    filter{
        name   = "virtualization-type"
        values=["hvm"]
    }
    filter{
        name="architecture"
        values=["x86_64"]
    }
}
resource "aws_security_group""k3s"{
    name = "ob-${var.target}-sg"
    vpc_id = data.aws_vpc.default.id
    
    ingress{
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = [var.allowed_admin_cidr]
        description = "SSH access from anywhere"
    }
        ingress{
        from_port   = 6443
        to_port     = 6443
        protocol    = "tcp"
        cidr_blocks = [var.allowed_admin_cidr]
        description = "Kubernetes API access from anywhere"
    }
        ingress{
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "HTTP access from anywhere"
    }
        ingress{
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "HTTPS access from anywhere"
    }
    egress{
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow all outbound traffic"
    }
}

resource "aws_key_pair" "k3s"{
    key_name   = "ob-${var.target}-key"
    public_key = var.ssh_public_key
}

resource "aws_instance" "k3s"{
    ami = data.aws_ami.ubuntu.id
    instance_type = var.instance_type
    vpc_security_group_ids = [aws_security_group.k3s.id]
    associate_public_ip_address = true
    key_name = aws_key_pair.k3s.key_name
    tags = {
        Name = "ob-${var.target}-k3s"
    }
    credit_specification {
      cpu_credits = "standard"
    }
    root_block_device {
        volume_size = var.root_volume_size
        volume_type = "gp3"
        delete_on_termination = true
    }

}
resource "aws_eip" "k3s"{
    count=var.enable_eip?1:0
    domain = "vpc"
    instance = aws_instance.k3s.id
}
