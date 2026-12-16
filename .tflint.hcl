config {
  call_module_type = "local"
}

# Bundled Terraform rules (naming, unused declarations, pinned versions, documented variables).
plugin "terraform" {
  enabled = true
  preset  = "all"
}
