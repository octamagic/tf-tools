variable "users" {
  description = <<-EOT
    The people, keyed by user name (without prefix):
      groups         IAM group names to join (e.g. from aws/iam-groups' group_names)
      console_access give them a console password (default true)
      tags           extra tags for this user
  EOT
  type = map(object({
    groups         = optional(list(string), [])
    console_access = optional(bool, true)
    tags           = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for k in keys(var.users) : can(regex("^[a-zA-Z0-9+=,.@_-]{1,64}$", k))])
    error_message = "User names may use letters, digits and + = , . @ _ - (max 64)."
  }
}

variable "name_prefix" {
  description = "Prepended verbatim to every user name, e.g. `acme-`. Empty by default, so a user signs in with just their name."
  type        = string
  default     = ""
}

variable "pgp_key" {
  description = "Base64 public PGP key (or `keybase:<user>`) to encrypt first passwords with, so state holds only ciphertext. Null stores them in state as sensitive values."
  type        = string
  default     = null
}

variable "path" {
  description = "IAM path for the users."
  type        = string
  default     = "/"
}

variable "tags" {
  description = "Tags applied to every user, merged with each user's own tags."
  type        = map(string)
  default     = {}
}
