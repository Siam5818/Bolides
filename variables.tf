variable "bucket_name" {
  description = "Nom du bucket S3"
  type        = string
}

variable "environment" {
  description = "Environnement (dev, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "Région AWS où créer le bucket"
  type        = string
  default     = "us-east-1"
}

variable "site_path" {
  description = "Chemin vers les fichiers du site"
  type        = string
  default     = "site"
}

variable "error_page" {
  description = "Page d'erreur du site"
  type        = string
  default     = "pages/error.html"
}

variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "Bolides Luxe"
}
