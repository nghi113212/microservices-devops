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

module "production-sg" {
  source = "../../modules/security-group"

  environment     = "production"
  container_ports = [for s in var.services : s.port]
  vpc_id          = data.terraform_remote_state.shared.outputs.vpc_id
}

module "alb" {
  source = "../../modules/alb"

  environment       = "production"
  alb_sg_id         = module.production-sg.alb_security_group_id
  public_subnet_ids = data.terraform_remote_state.shared.outputs.public_subnet_ids
  services          = var.services
  vpc_id            = data.terraform_remote_state.shared.outputs.vpc_id
}

module "msk" {
  source = "../../modules/msk"

  environment            = "production"
  subnet_ids             = data.terraform_remote_state.shared.outputs.private_subnet_ids
  kafka_version          = var.kafka_version
  number_of_broker_nodes = var.number_of_broker_nodes
  broker_size            = var.broker_size
  volume_size            = var.volume_size
  msk_sg_id              = module.production-sg.msk_security_group_id
}

locals {
  msk_topic_arn_prefix = replace(module.msk.cluster_arn, ":cluster/", ":topic/")
  msk_group_arn_prefix = replace(module.msk.cluster_arn, ":cluster/", ":group/")
}

module "ecs" {
  source = "../../modules/ecs"

  environment          = "production"
  brokers_sasl_iam     = module.msk.bootstrap_brokers_sasl_iam
  services             = var.services
  msk_cluster_arn      = module.msk.cluster_arn
  msk_topic_arn_prefix = local.msk_topic_arn_prefix
  msk_group_arn_prefix = local.msk_group_arn_prefix
  public_subnet_ids    = data.terraform_remote_state.shared.outputs.public_subnet_ids
  ecs_sg_id            = module.production-sg.ecs_security_group_id
  target_group_arns    = module.alb.target_group_arns
}


module "monitoring" {
  source = "../../modules/monitoring"

  cluster_name  = module.ecs.cluster_name
  service_names = module.ecs.service_names

  alb_arn          = module.alb.alb_arn
  target_group_arns = module.alb.target_group_arns

  enable_cpu_alarm              = true
  enable_unhealthy_target_alarm = true
  enable_5xx_alarms             = true
  enable_dashboard              = true
}

