# --- Configuración del Proveedor ---
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# --- Recurso del Bucket S3 ---
resource "aws_s3_bucket" "log_bucket" {
  bucket = "david-logs-proyecto4-12345" # <-- ¡RECUERDA CAMBIAR ESTO SI USAS OTRO NOMBRE! 
}

# --- IAM Role para la Función Lambda ---
resource "aws_iam_role" "lambda_exec_role" {
  name = "lambda-security-analyzer-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# --- Políticas de Permisos para la Lambda ---
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_s3_policy" {
  name = "lambda-s3-read-policy"
  role = aws_iam_role.lambda_exec_role.id
  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action   = "s3:GetObject",
        Effect   = "Allow",
        Resource = "${aws_s3_bucket.log_bucket.arn}/*"
      }
    ]
  })
}

# --- Sube el código .zip de la Lambda a S3 ---
resource "aws_s3_object" "lambda_zip" {
  bucket = aws_s3_bucket.log_bucket.id
  key    = "function.zip" 
  source = "../function.zip"
  etag   = filemd5("../function.zip")
}

# --- Recurso de la Función Lambda (TIPO ZIP) ---
resource "aws_lambda_function" "security_analyzer_lambda" {
  s3_bucket        = aws_s3_bucket.log_bucket.id
  s3_key           = aws_s3_object.lambda_zip.key
  source_code_hash = aws_s3_object.lambda_zip.etag
  
  function_name    = "SecurityLogAnalyzer"
  role             = aws_iam_role.lambda_exec_role.arn
  handler          = "main.handler"
  runtime          = "python3.9"
  
  memory_size      = 256
  timeout          = 30
}

# --- Conexión entre S3 y Lambda (El Disparador) ---
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3ToInvokeFunction"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_analyzer_lambda.arn
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.log_bucket.arn
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.log_bucket.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.security_analyzer_lambda.arn
    events              = ["s3:ObjectCreated:*"]
    filter_suffix       = ".log"
  }

  depends_on = [aws_lambda_permission.allow_s3]
}
