output "bastion_public_ip" {
  description = "Public IP to SSH into the bastion"
  value       = aws_instance.bastion.public_ip
}

output "bastion_sg_id" {
  description = "Bastion security group; private hosts allow SSH only from it"
  value       = aws_security_group.bastion.id
}
