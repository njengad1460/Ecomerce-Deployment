provider "aws" {
  region = var.region
}

module "secrets" {
  source           = "../modules/secrets"
  project_name     = var.project_name
  environment      = var.environment
  db_root_password = var.db_root_password
  db_password      = var.db_password
}

module "ecr" {
  source       = "../modules/ecr"
  project_name = var.project_name
}

module "networking" {
  source         = "../modules/networking"
  project_name   = var.project_name
  vpc_cidr       = var.vpc_cidr
  public_subnets = var.public_subnets
}

module "security" {
  source       = "../modules/security"
  project_name = var.project_name
  vpc_id       = module.networking.vpc_id
  ssh_location = var.ssh_location
  secret_id    = module.secrets.secret_id
  secret_arn   = module.secrets.secret_arn
}

module "asg" {
  source                    = "../modules/asg"
  project_name              = var.project_name
  instance_type             = var.instance_type
  subnet_id                 = module.networking.public_subnet_ids[0]
  ec2_sg_id                 = module.security.ec2_sg_id
  iam_instance_profile_name = module.security.ec2_instance_profile_name
  backend_image_uri         = "${module.ecr.backend_repository_url}:latest"
  frontend_image_uri        = "${module.ecr.frontend_repository_url}:latest"
  region                    = var.region
  secret_id                 = module.secrets.secret_id
  key_name                  = var.key_name
  cognito_user_pool_id      = var.cognito_user_pool_id
  cognito_client_id         = var.cognito_client_id
  admin_group_names         = var.admin_group_names
  s3_bucket_name            = var.s3_bucket_name
}

module "cdn_serverless" {
  source             = "../modules/cdn_serverless"
  project_name       = var.project_name
  origin_domain_name = module.asg.public_dns
}
