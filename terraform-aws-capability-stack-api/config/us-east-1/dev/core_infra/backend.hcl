bucket       = "fortis-terraform-centralized-state"
key          = "env/450873725414/us-east-1/capability-stack/api/infra_deployment.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true
assume_role = {
  role_arn    = "arn:aws:iam::450873725414:role/atlantis-role"
  external_id = "atlantis-terraform"
}