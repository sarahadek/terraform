provider "aws" {
  region = var.region
}

# 1. Create the S3 Bucket (The Physical Storage)
resource "aws_s3_bucket" "raw_data" {
  bucket = "${var.project_name}-raw-storage-2026"
  
  # Add this line to allow deletion of a non-empty bucket
  force_destroy = true 
}
# 2. Create a Glue Database (The Logical Folder)
resource "aws_glue_catalog_database" "weather_db" {
  name = "weather_raw_db"
}

# 3. Create an IAM Role (The Permissions)
# This allows the Glue Crawler to "talk" to S3.
resource "aws_iam_role" "glue_role" {
  name = "GlueCrawlerRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "glue.amazonaws.com" }
    }]
  })
}

# Attach the standard AWS Policy so Glue can actually see S3
resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

# 4. The Glue Crawler (The Metadata Robot)
resource "aws_glue_crawler" "weather_crawler" {
  database_name = aws_glue_catalog_database.weather_db.name
  name          = "london_weather_crawler"
  role          = aws_iam_role.glue_role.arn

  s3_target {
    path = "s3://${aws_s3_bucket.raw_data.bucket}/raw/"
  }
}

