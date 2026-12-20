config {
  # Module inspection stays off: `terraform validate` in CI already checks
  # module wiring, and enabling it would require `tflint --init` (plugin
  # downloads) in every module directory.
  call_module_type = "none"
}
