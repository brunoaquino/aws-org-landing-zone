locals {
  trail_arn = "arn:aws:cloudtrail:${var.home_region}:${var.account_id}:trail/${var.trail_name}"
}

resource "aws_s3_bucket" "organization_trail" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy
  tags          = merge(var.tags, { Purpose = "organization-cloudtrail" })
}

resource "aws_s3_bucket_public_access_block" "organization_trail" {
  bucket = aws_s3_bucket.organization_trail.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "organization_trail" {
  bucket = aws_s3_bucket.organization_trail.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "organization_trail" {
  bucket = aws_s3_bucket.organization_trail.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_versioning" "organization_trail" {
  bucket = aws_s3_bucket.organization_trail.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "organization_trail" {
  bucket = aws_s3_bucket.organization_trail.id

  rule {
    id     = "expire-trail-objects"
    status = "Enabled"

    filter {}

    expiration {
      days = var.retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.organization_trail]
}

data "aws_iam_policy_document" "organization_trail" {
  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.organization_trail.arn]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = [local.trail_arn]
    }
  }

  statement {
    sid    = "AWSCloudTrailWriteOrganization"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions = ["s3:PutObject"]
    resources = [
      "${aws_s3_bucket.organization_trail.arn}/AWSLogs/${var.organization_id}/*",
      "${aws_s3_bucket.organization_trail.arn}/AWSLogs/${var.account_id}/*",
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = [local.trail_arn]
    }
  }
}

resource "aws_s3_bucket_policy" "organization_trail" {
  bucket = aws_s3_bucket.organization_trail.id
  policy = data.aws_iam_policy_document.organization_trail.json

  depends_on = [
    aws_s3_bucket_public_access_block.organization_trail,
    aws_s3_bucket_ownership_controls.organization_trail,
  ]
}

resource "aws_cloudtrail" "organization" {
  name                          = var.trail_name
  s3_bucket_name                = aws_s3_bucket.organization_trail.id
  include_global_service_events = true
  is_multi_region_trail         = true
  is_organization_trail         = true
  enable_log_file_validation    = true
  enable_logging                = true

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  tags = merge(var.tags, { Purpose = "organization-cloudtrail" })

  depends_on = [aws_s3_bucket_policy.organization_trail]
}
