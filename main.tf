terraform {
  required_providers {
    vercel = {
      source  = "vercel/vercel"
      version = ">= 3.0.0"
    }
  }
}

# ---------- Variables ----------
variable "vercel_api_token" {
  description = "Vercel API token"
  type        = string
  sensitive   = true
}

variable "team_id" {
  description = "Vercel team ID"
  type        = string
}

variable "project_name" {
  description = "Name of the Vercel project"
  type        = string
}

variable "github_repo" {
  description = "GitHub repo in owner/name format"
  type        = string
}

variable "branch" {
  description = "Branch to deploy"
  type        = string
  default     = "main"
}

variable "framework" {
  description = "Framework preset (nextjs, vite, create-react-app, etc.)"
  type        = string
  default     = "vite"
}

variable "root_directory" {
  description = "Folder in the repo that contains package.json (null = repo root)"
  type        = string
  default     = null
}

# ---------- Provider (only ONE block) ----------
provider "vercel" {
  api_token = var.vercel_api_token
  team      = var.team_id
}

# ---------- Project ----------
resource "vercel_project" "sgt" {
  name           = var.project_name
  framework      = var.framework
  root_directory = var.root_directory

  git_repository = {
    type              = "github"
    repo              = var.github_repo
    production_branch = var.branch
  }
}

# ---------- Deployment ----------
resource "vercel_deployment" "sgt" {
  project_id = vercel_project.sgt.id
  ref        = var.branch
  production = true
}

# ---------- Output ----------
output "website_url" {
  value = "https://${vercel_deployment.sgt.url}"
}