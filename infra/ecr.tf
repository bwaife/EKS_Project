# ECR Repo for Supoclip images
resource "aws_ecr_repository" "supoclip_images" {
  for_each             = toset(["supoclip-backend", "supoclip-frontend", "supoclip-worker"])
  name                 = each.key
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

# Keep only the last 5 images per repository (each image is ~10 GB)
resource "aws_ecr_lifecycle_policy" "supoclip_lifecycle" {
  for_each   = aws_ecr_repository.supoclip_images
  repository = each.value.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep only the last 5 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 5
      }
      action = {
        type = "expire"
      }
    }]
  })

}

# Supolcip App Secret for ECR credentials
resource "aws_secretsmanager_secret" "supoclip_ecr_credentials" {
  name                    = "supoclip/app"
  recovery_window_in_days = 0

}