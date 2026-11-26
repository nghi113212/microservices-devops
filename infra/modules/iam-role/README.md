# GitHub Actions deployment IAM-role module

Creates separate IAM roles for the `staging` and `production` environments. The roles trust GitHub Actions through the supplied OIDC provider and restrict federation to tokens whose subject matches the repository/environment prefix.

Each role can read ECR images and update the environment's ECS services. The staging role can also push images to ECR and write the approved-image-digest SSM parameter; production is read-only for that parameter. Both roles can register task definitions, inspect ECS resources, and pass only the matching ECS task and execution roles to ECS tasks.

