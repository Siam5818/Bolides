##############
# S3 BUCKET
##############
resource "aws_s3_bucket" "website_bucket" {
    bucket = var.bucket_name

    tags = {
        Environment = var.environment
        Project     = var.project_name
    }
}

########################
# STATIC WEBSITE CONFIG
########################
resource "aws_s3_bucket_website_configuration" "website_config" {
    bucket = aws_s3_bucket.website_bucket.id

    index_document {
        suffix = "index.html"
    }

    error_document {
        key = var.error_page
    }
}

####################################
# UPLOAD WEBSITE FILES (HTML + CSS)
####################################
resource "aws_s3_object" "website_files" {

    for_each = fileset("${path.module}/${var.site_path}", "**/*")
    bucket = aws_s3_bucket.website_bucket.id
    key = each.value
    source = "${path.module}/${var.site_path}/${each.value}"
    content_type = lookup(
    {

        html = "text/html"
        css = "text/css"
        js = "application/javascript"
        jpg  = "image/jpeg"
        jpeg = "image/jpeg"
        png  = "image/png"
        svg  = "image/svg+xml"
    },

    regex("\\.([^.]+)$", each.value)[0],
    "application/octet-stream"

    )
}

#########################
# PUBLIC ACCESS SETTINGS
#########################
resource "aws_s3_bucket_public_access_block" "public_access" {

    bucket = aws_s3_bucket.website_bucket.id
    block_public_acls = false
    block_public_policy = false
    ignore_public_acls = false
    restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "public_policy" {

    bucket = aws_s3_bucket.website_bucket.id
    depends_on = [aws_s3_bucket_public_access_block.public_access]
    policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
        {
    Effect = "Allow"
    Principal = "*"
    Action = "s3:GetObject"
    Resource = "${aws_s3_bucket.website_bucket.arn}/*"
        }
    ]
})
}

####################
# OUTPUT WEBSITE URL
####################
output "website_url" {
    description = "URL du site web statique S3"
    value = "http://${aws_s3_bucket.website_bucket.bucket}.s3-website-${var.aws_region}.amazonaws.com"
}