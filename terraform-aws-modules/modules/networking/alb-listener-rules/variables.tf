variable "listener_arn" {
  description = "ARN of the listener to attach rules to"
  type        = string
}

variable "rules" {
  description = "List of listener rules"
  type = list(object({
    priority       = number
    actions        = list(map(any))
    conditions     = list(map(any))
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to rules"
  type        = map(string)
  default     = {}
}
