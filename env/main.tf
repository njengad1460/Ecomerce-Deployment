provider "aws" {
  region = var.region
}

module "secrets" {
  source       = "../../modules/secrets"
  project_name = var.project_name
  environment  = var.environment
}

module "ecr" {
  source       = "../../modules/ecr"
  project_name = var.project_name
}

module "networking" {
  source           = "../../modules/networking"
  project_name     = var.project_name
  vpc_cidr         = var.vpc_cidr
  public_subnets   = var.public_subnets
}

module "security" {
  source       = "../../modules/security"
  project_name = var.project_name
  vpc_id       = module.networking.vpc_id
  ssh_location = var.ssh_location
  secret_id    = module.secrets.secret_id

}

module "asg" {
  source                    = "../../modules/asg"
  project_name              = var.project_name
  instance_type             = var.instance_type
  subnet_ids                = module.networking.public_subnet_ids
  ec2_sg_id                 = module.security.ec2_sg_id
  min_size                  = var.min_size
  max_size                  = var.max_size
  desired_capacity          = var.desired_capacity
  enable_autoscaling        = var.enable_autoscaling
  iam_instance_profile_name = module.security.ec2_instance_profile_name
  backend_image_uri         = var.backend_image_uri
  frontend_image_uri        = var.frontend_image_uri
  region                    = var.region
  secret_id                 = module.secrets.secret_id
  # key_name                  = var.key_name
}

module "cdn_serverless" {
  source       = "../../modules/cdn_serverless"
  project_name = var.project_name
}
