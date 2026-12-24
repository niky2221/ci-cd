module "Jenkins" {
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = "Jenkins"

  instance_type = "m7i-flex.large"
  vpc_security_group_ids = ["sg-0331fb2c91e7dbefd"]
  subnet_id     = "subnet-0f1a41a6d347fb77e"
  ami = data.aws_ami.devops-practice.id
  user_data = file("${path.module}/jenkins.sh")

  tags = {
    Name = "Jenkins"
  }

  root_block_device = {
    size = 50 # increased from e.g. 20 GiB
    type = "gp3"
    encrypted = true
    delete_on_termination = true
  }
  
}

module "Jenkins-agent" {
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = "Jenkins-Agent"

  instance_type = "m7i-flex.large"
  vpc_security_group_ids = ["sg-0331fb2c91e7dbefd"]
  subnet_id     = "subnet-0f1a41a6d347fb77e"
  ami = data.aws_ami.devops-practice.id
  user_data = file("${path.module}/Jenkins-agent.sh")

  tags = {
    Name = "Jenkins-Agent"
  }

  root_block_device = {
    size = 50 # increased from e.g. 20 GiB
    type = "gp3"
    encrypted = true
    delete_on_termination = true
  }
  
}


module "records" {
  source  = "terraform-aws-modules/route53/aws//modules/records"
  version = "~> 2.8" # check the registry for the latest compatible release

  zone_name = var.domain_name

  records = [
    {
      name    = "Jenkins"
      type    = "A"
      ttl     = 1
      records = [
        module.Jenkins.public_ip
      ]
      allow_overwrite = true
    },
    {
      name    = "Jenkins-agent"
      type    = "A"
      ttl     = 1
      records = [
        module.Jenkins-agent.private_ip
      ]
      allow_overwrite = true
    }
  ]
}
