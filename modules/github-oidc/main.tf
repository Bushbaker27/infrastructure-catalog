# GitHub Actions -> AWS with no stored keys. Two roles so a pull request can never change infrastructure:
#   github-plan  : any PR in the listed repos, read-only, denied reads of app data.
#   github-apply : only pushes to main, full access to this (single-workload) account.
# Fixed role names let the shared workflow build the ARN from the account id.

module "provider" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-oidc-provider"
  version = "6.11.3"
}

module "plan" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.11.3"

  name               = "github-plan"
  use_name_prefix    = false
  enable_github_oidc = true
  oidc_subjects      = [for repo in var.repositories : "${repo}:pull_request"]

  policies = { ReadOnlyAccess = "arn:aws:iam::aws:policy/ReadOnlyAccess" }

  create_inline_policy = true
  inline_policy_permissions = {
    # S3-native state locking writes a .tflock object next to the state.
    StateLock = {
      actions   = ["s3:PutObject", "s3:DeleteObject"]
      resources = ["arn:aws:s3:::${var.state_bucket}/*.tflock"]
    }
    # ReadOnlyAccess can read data, not just configuration. PR code runs with this role, so block the data.
    DenyObjectReadsOutsideState = {
      effect        = "Deny"
      actions       = ["s3:GetObject*"]
      not_resources = ["arn:aws:s3:::${var.state_bucket}/*"]
    }
    DenyDataReads = {
      effect = "Deny"
      actions = [
        "dynamodb:GetItem", "dynamodb:BatchGetItem", "dynamodb:Query", "dynamodb:Scan", "dynamodb:GetRecords",
        "ssm:GetParameter*", "secretsmanager:GetSecretValue",
        "logs:GetLogEvents", "logs:FilterLogEvents", "logs:StartQuery", "logs:GetQueryResults",
        "cognito-idp:ListUsers", "cognito-idp:ListUsersInGroup", "cognito-idp:AdminGetUser",
      ]
      resources = ["*"]
    }
    # Only Lambda may decrypt with KMS, so PR code cannot decrypt app data directly.
    DenyKmsDecryptOutsideLambda = {
      effect    = "Deny"
      actions   = ["kms:Decrypt"]
      resources = ["*"]
      condition = [{ test = "StringNotLike", variable = "kms:ViaService", values = ["lambda.*.amazonaws.com"] }]
    }
    # Lambda returns function environment variables only if the caller can decrypt the aws/lambda key.
    AllowLambdaEnvDecrypt = {
      actions   = ["kms:Decrypt"]
      resources = [data.aws_kms_alias.lambda.target_key_arn]
      condition = [{ test = "StringLike", variable = "kms:ViaService", values = ["lambda.*.amazonaws.com"] }]
    }
  }
}

# AWS-managed key that encrypts Lambda environment variables (one per account and region).
data "aws_kms_alias" "lambda" {
  name = "alias/aws/lambda"
}

module "apply" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.11.3"

  name               = "github-apply"
  use_name_prefix    = false
  enable_github_oidc = true
  oidc_subjects      = [for repo in var.repositories : "${repo}:ref:refs/heads/main"]

  policies = var.apply_policy_arns
}
