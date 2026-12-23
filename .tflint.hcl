# TFLint: catches problems `terraform validate` doesn't (undocumented variables, unpinned versions, unused declarations).
# The "terraform" ruleset is bundled with tflint, no `tflint --init` download needed.
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
# The AWS ruleset (invalid instance types, etc.) is added in item 3, when the pipeline gets AWS access.
