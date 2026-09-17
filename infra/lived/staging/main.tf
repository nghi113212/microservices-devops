data "terraform_remote_state" "shared" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket_name
    key          = "microservices-devops/shared/terraform.tfstate"
    region       = var.aws_region
    encrypt      = true
    use_lockfile = true
  }
}

module "staging-sg" {
  source = "../../modules/security-group"

  environment = "staging"
  vpc_id      = data.terraform_remote_state.shared.outputs.vpc_id
}

module "staging" {
  source = "../../modules/msk"

  environment            = "staging"
  subnet_ids             = data.terraform_remote_state.shared.outputs.private_subnet_ids
  kafka_version          = var.kafka_version
  number_of_broker_nodes = var.number_of_broker_nodes
  broker_size            = var.broker_size
  volume_size            = var.volume_size
  msk_sg_id              = module.staging-sg.msk_security_group_id
}
