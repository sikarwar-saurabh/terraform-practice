resource "aws_key_pair" "my_key"{
 
key_name = "terra-key-ec2"

public_key = file("terra-key-ec2.pub")
}


resource "aws_default_vpc" "default" {
}


resource "aws_security_group" "my_security_group"{

name = "automate-sg"

description = "this will add a TF generated security group"

vpc_id = aws_default_vpc.default.id                     #interpolation


#inbound_rules

ingress {
    from_port = 22
    to_port  = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH Open"
}


ingress {
          from_port = 80 
          to_port = 80 
          protocol = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTP Open"
}

#outbound_rules

egress {
       from_port = 0
       to_port = 0 
       protocol = "-1"
       cidr_blocks = ["0.0.0.0/0"]
       description = "All Access Open Outbound"
}
}
# ec2 instance 

resource "aws_instance" "my_instance" {
                                               #  count = 2  # meta argument
                                       for_each = tomap({
                                       tws-junoon-automate-micro = "t3.micro"
                                       tws-junoon-automate-micro-2 = "t3.micro"
                                     })

                                       depends_on = [ aws_security_group.my_security_group,aws_key_pair.my_key ]
                                       key_name = aws_key_pair.my_key.key_name
                                       security_groups = [aws_security_group.my_security_group.name]
                                       instance_type =  each.value    #var.ec2_instance_type
                                       ami = var.ec2_ami_id #ubuntu
                                       user_data = file("install_nginx.sh")
                                       root_block_device {
                                                           volume_size = var.ec2_root_storage_size
                                                           volume_type = "gp3"
                                                         }
                                       tags = {
                                             name = each.key           #"automate-by-terraform"
                                           }
                                       }

