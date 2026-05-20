module "s3" {
  source = "git@github.com:fortis-internal/terraform-aws-s3.git?ref=v1.0.0"

  bucket_name        = format("fortis-%s-%s-artifacts", var.environment, var.service)
  enable_versioning  = true
  enable_eventbridge = true
  sse_algorithm      = "aws:kms"
  kms_key_id         = data.aws_kms_key.s3_encryption.id
  tags               = local.default_tags
}

# Allow the Bitbucket blue-green pipelines role (in the 450873725414 account)
# to upload artifact.zip to this bucket to trigger CodePipeline
resource "aws_s3_bucket_policy" "allow_bitbucket_bg_upload" {
  bucket = module.s3.bucket_id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowBitbucketBGPipelineUpload"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::450873725414:role/bitbucket-blue-green-pipelines-role"
        }
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:GetObjectVersion"
        ]
        Resource = "${module.s3.bucket_arn}/*"
      },
      {
        Sid    = "AllowBitbucketBGPipelineList"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::450873725414:role/bitbucket-blue-green-pipelines-role"
        }
        Action   = "s3:ListBucket"
        Resource = module.s3.bucket_arn
      }
    ]
  })
}

# Grant the Bitbucket role access to use the S3 KMS key in this account
resource "aws_kms_grant" "bitbucket_bg_s3_kms" {
  name              = "bitbucket-bg-pipelines-s3-grant"
  key_id            = data.aws_kms_key.s3_encryption.id
  grantee_principal = "arn:aws:iam::450873725414:role/bitbucket-blue-green-pipelines-role"
  operations        = ["GenerateDataKey", "Decrypt"]
}
