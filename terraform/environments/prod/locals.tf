data "aws_caller_identity" "current" {}

locals {
  workload_permissions_boundary_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/${var.project_name}-workload-permissions-boundary"
}
