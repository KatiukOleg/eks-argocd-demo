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