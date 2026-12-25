variable "name_prefix" {
  description = "Prefix for every group and policy name, e.g. `acme` gives `acme-admins`."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9+=,.@_-]{0,40}$", var.name_prefix))
    error_message = "name_prefix must start with a letter and use only IAM name characters (max 41)."
  }
}

variable "create_admin_group" {
  description = "Create `<prefix>-admins` with AdministratorAccess."
  type        = bool
  default     = true
}

variable "create_poweruser_group" {
  description = "Create `<prefix>-powerusers` with PowerUserAccess (everything except IAM and Organizations)."
  type        = bool
  default     = true
}

variable "create_readonly_group" {
  description = "Create `<prefix>-readonly` with ReadOnlyAccess."
  type        = bool
  default     = true
}

variable "custom_groups" {
  description = "Extra groups: map of group suffix to the managed policy ARNs it carries, e.g. `{ billing = [\"arn:aws:iam::aws:policy/job-function/Billing\"] }`."
  type        = map(list(string))
  default     = {}
}

variable "enforce_mfa" {
  description = "Attach a policy to every group that denies everything except MFA self-enrolment until the session has MFA. Turning this off lets a stolen password or access key act alone."
  type        = bool
  default     = true
}

variable "manage_password_policy" {
  description = "Set the account password policy (16+ characters, all classes, no reuse of the last 12). The policy is account-wide; turn this off if something else manages it."
  type        = bool
  default     = true
}

variable "path" {
  description = "IAM path for the groups and policy."
  type        = string
  default     = "/"
}

variable "tags" {
  description = "Tags for taggable resources (the MFA policy). IAM groups cannot be tagged."
  type        = map(string)
  default     = {}
}
