# Test module: proves the catalog -> unit -> live-repo chain and the target account, creates nothing billable.
data "aws_caller_identity" "current" {}

resource "terraform_data" "self" {
  input = var.text
}
