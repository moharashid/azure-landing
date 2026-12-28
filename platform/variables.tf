variable "connectivity_subscription_id" {
  description = "ID of the Connectivity subscription that holds the hub network."
  type        = string
  sensitive   = true

}

variable "alert_email" {
  description = "Email address to send alerts to."
  type        = string
  default     = "test@domain.com"
  sensitive   = true
}