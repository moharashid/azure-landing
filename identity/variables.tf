variable "group_members" {
  description = "User principal names for each group, keyed by group."
  type        = map(list(string))
}