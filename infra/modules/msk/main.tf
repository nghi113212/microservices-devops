resource "aws_msk_configuration" "this" {
  name = "microservice-devops-msk-${var.environment}-configuration"
  server_properties = <<PROPERTIES
auto.create.topics.enable = true
PROPERTIES
}

resource "aws_msk_cluster" "main" {
  cluster_name           = "microservice-devops-msk-${var.environment}-cluster"
  kafka_version          = var.kafka_version
  number_of_broker_nodes = var.number_of_broker_nodes
  configuration_info {
    arn = aws_msk_configuration.this.arn
    revision = aws_msk_configuration.this.latest_revision
  }

  client_authentication {
    sasl {
      iam = true
    }
  }

  broker_node_group_info {
    instance_type   = var.broker_size
    client_subnets  = var.subnet_ids
    security_groups = [var.msk_sg_id]

    storage_info {
      ebs_storage_info {
        volume_size = var.volume_size
      }
    }
  }
}
