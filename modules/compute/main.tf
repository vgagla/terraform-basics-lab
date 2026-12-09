resource "aws_instance" "test-instance" {
  ami = "ami-0e34b50e714a297f1"
  instance_type = var.instance_type
    
  tags = {
    Name = var.Name
    Environment = var.Environment
  }
  
  #Provisioners : local-exec
  provisioner "local-exec" {
    command = "echo Ec2 ip address is ${self.public_ip}"
  }
  lifecycle {
    create_before_destroy = true
    ignore_changes = [
      tags["Name"],
      tags["Environment"]
    ]
  }
}
