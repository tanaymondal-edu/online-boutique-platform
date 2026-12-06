output "target" {
value= var.target  
}
output "instance_id" {
    value=aws_instance.k3s.id
}
output "public_ip" {
    value=var.enable_eip ? aws_eip.k3s[0].public_ip : aws_instance.k3s.public_ip
    sensitive = true
}

