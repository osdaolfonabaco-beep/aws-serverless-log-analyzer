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

# --- Recurso del Bucket S3 (CON VERSIONADO)---
resource "aws_s3_bucket" "log_bucket" {
  bucket = "david-logs-proyecto4-12345" # <-- ¡CAMBIA ESTE NOMBRE!
  versioning { enabled = true }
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

resource "aws_iam_role_policy" "lambda_policy" {
  name = "lambda-security-analyzer-policy"
  role = aws_iam_role.lambda_exec_role.id
  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        Effect   = "Allow",
        Resource = "arn:aws:logs:us-east-1:*:*"
      },
      {
        Action   = "s3:GetObject",
        Effect   = "Allow",
        Resource = "${aws_s3_bucket.log_bucket.arn}/*"
      }
    ]
  })
}

# --- NUEVO: Recurso para la Lambda Layer ---
resource "aws_lambda_layer_version" "pandas_numpy_layer" {
  filename            = "lambda_layer.zip"
  layer_name          = "pandas-numpy-layer"
  compatible_runtimes = ["python3.9"]
}

# --- Sube el código de la Lambda a S3 ---
resource "aws_s3_object" "lambda_zip" {
  bucket = aws_s3_bucket.log_bucket.id
  key    = "function.zip"
  source = "function.zip" # Ahora usamos el zip simple
  etag   = filemd5("function.zip")
}

# --- Recurso de la Función Lambda (AHORA CON LAYER) ---
resource "aws_lambda_function" "security_analyzer_lambda" {
  s3_bucket        = aws_s3_bucket.log_bucket.id
  s3_key           = aws_s3_object.lambda_zip.key
  source_code_hash = aws_s3_object.lambda_zip.etag # Volvemos a etag porque el zip es pequeño

  function_name    = "SecurityLogAnalyzer"
  role             = aws_iam_role.lambda_exec_role.arn
  handler          = "main.handler"
  runtime          = "python3.9"
  
  # Añadimos la referencia a nuestra nueva layer
  layers = [aws_lambda_layer_version.pandas_numpy_layer.arn]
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
  }
  depends_on = [aws_lambda_permission.allow_s3]
}
