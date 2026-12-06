variable "account_id" {
  type = string

  validation {
    condition = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Set the 12-digit target AWS account ID"
  }
}

variable "project" {
    type = string
}

variable "region" {
    type = string
}

variable "environment" {
    type = string

    validation {
      condition = contains(["dev", "prod"], var.environment)
      error_message = "Use dev or prod."
    }
}