resource "aws_s3_bucket" "state" {
    bucket = "eks-argocd-demo-${var.account_id}-${var.region}-${var.environment}-tfstate"

    lifecycle {
      prevent_destroy = true
    }

    tags = {
        Project = var.project
        Environment = var.environment 
    }
}

resource "aws_s3_bucket_ownership_controls" "state" {
    bucket = aws_s3_bucket.state.id

    rule {
        object_ownership = "BucketOwnerEnforced"
    }
}

resource "aws_s3_bucket_public_access_block" "state" {
    bucket = aws_s3_bucket.state.id
    block_public_acls = true
    block_public_policy = true
    ignore_public_acls = true
    restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "state" {
    bucket = aws_s3_bucket.state.id

    versioning_configuration {
      status = "Enabled"
    }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
    bucket = aws_s3_bucket.state.id

    rule {
        apply_server_side_encryption_by_default {
          sse_algorithm = "AES256"
        }
    }
}

data "aws_iam_policy_document" "state" {
    statement {
        sid = "DenyInsecureTransport"
        effect = "Deny"
        actions = ["s3:*"]
        resources = [
            aws_s3_bucket.state.arn,
            "${aws_s3_bucket.state.arn}/*"
        ]

        principals {
          type = "*"
          identifiers = ["*"]
        }

        condition {
          test = "Bool"
          variable = "aws:SecureTransport"
          values = ["false"]
        }
    }
}

resource "aws_s3_bucket_policy" "state" {
    bucket = aws_s3_bucket.state.id
    policy = data.aws_iam_policy_document.state.json
}