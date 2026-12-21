variable "name_prefix" {
  description = "Prefix for the analyzer names."
  type        = string
}

variable "scope" {
  description = "`account`, or `organization` when deployed in the management (or delegated admin) account to cover every member account."
  type        = string
  default     = "account"

  validation {
    condition     = contains(["account", "organization"], var.scope)
    error_message = "scope must be account or organization."
  }
}

variable "enable_unused_access" {
  description = "Also create the paid unused-access analyzer (~$0.20 per IAM role or user per month)."
  type        = bool
  default     = false
}

variable "unused_access_age_days" {
  description = "Days without use before a permission is reported as unused."
  type        = number
  default     = 90

  validation {
    condition     = var.unused_access_age_days >= 1 && var.unused_access_age_days <= 365
    error_message = "unused_access_age_days must be between 1 and 365."
  }
}

variable "tags" {
  description = "Tags for the analyzers."
  type        = map(string)
  default     = {}
}
