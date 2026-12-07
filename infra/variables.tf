variable "target" {
    type= string
    description = "The target environment"
    nullable = false
}
variable "aws_region" {
    type= string
    description = "The AWS region to deploy resources"
    nullable = false
    default = "us-east-1"
}
variable "instance_type" {
    type= string
    description = "The instance type for the EC2 instance"
    nullable = false
    default = "t3.medium"
}
variable "root_volume_size"{
    type=number
    description = "The size of the root volume in GB"
    nullable = false
    default = 25
}
variable "enable_eip"{
    type=bool
    description = "Whether to enable Elastic IP for the EC2 instance"
    default = true
}
variable "allowed_admin_cidr"{
    type=string
    description="Allowed CIDR"
    nullable=false
    default="0.0.0.0/0"
}
variable "ssh_public_key"{
    type= string
    description = "The SSH public key for accessing the EC2 instance"
    nullable = false
    sensitive = true
}