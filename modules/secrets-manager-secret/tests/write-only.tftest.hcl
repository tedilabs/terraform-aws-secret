mock_provider "aws" {}
mock_provider "telemetry" {}

variables {
  name           = "write-only-test"
  resource_group = { enabled = false }
  telemetry      = { enabled = false }
}

run "write_only_key_value" {
  command = apply

  variables {
    kv_value_wo      = { username = "test", password = "dummy-kv-secret" }
    value_wo_version = 1
  }

  assert {
    condition = (
      aws_secretsmanager_secret_version.latest[0].secret_string_wo_version == 1 &&
      aws_secretsmanager_secret_version.latest[0].secret_string == null &&
      aws_secretsmanager_secret_version.latest[0].secret_binary == null &&
      output.value == null
    )
    error_message = "The default KEY_VALUE type must use only the write-only argument."
  }
}

run "write_only_text" {
  command = apply

  variables {
    type             = "TEXT"
    text_value_wo    = "dummy-text-secret"
    value_wo_version = 2
  }

  assert {
    condition = (
      aws_secretsmanager_secret_version.latest[0].secret_string_wo_version == 2 &&
      aws_secretsmanager_secret_version.latest[0].secret_string == null &&
      output.value == null
    )
    error_message = "Changing the revision must keep the new text out of state and outputs."
  }
}

run "reject_missing_revision" {
  command = plan
  variables {
    type          = "TEXT"
    text_value_wo = "dummy-text-secret"
  }
  expect_failures = [var.text_value_wo]
}

run "reject_missing_value" {
  command = plan
  variables {
    value_wo_version = 1
  }
  expect_failures = [var.kv_value_wo]
}

run "reject_empty_text" {
  command = plan
  variables {
    type             = "TEXT"
    text_value_wo    = ""
    value_wo_version = 1
  }
  expect_failures = [var.text_value_wo]
}

run "reject_empty_map" {
  command = plan
  variables {
    kv_value_wo      = {}
    value_wo_version = 1
  }
  expect_failures = [var.kv_value_wo]
}

run "reject_both_write_only_values" {
  command = plan
  variables {
    text_value_wo    = "dummy-text-secret"
    kv_value_wo      = { password = "dummy-kv-secret" }
    value_wo_version = 1
  }
  expect_failures = [var.text_value_wo]
}

run "reject_legacy_text" {
  command = plan
  variables {
    type             = "TEXT"
    text_value       = "legacy"
    text_value_wo    = "dummy-text-secret"
    value_wo_version = 1
  }
  expect_failures = [var.value_wo_version]
}

run "reject_legacy_map" {
  command = plan
  variables {
    kv_value         = { password = "legacy" }
    kv_value_wo      = { password = "dummy-kv-secret" }
    value_wo_version = 1
  }
  expect_failures = [var.value_wo_version]
}

run "reject_binary" {
  command = plan
  variables {
    type             = "BINARY"
    value_wo_version = 1
  }
  expect_failures = [var.value_wo_version]
}

run "reject_zero_revision" {
  command = plan
  variables {
    kv_value_wo      = { password = "dummy-kv-secret" }
    value_wo_version = 0
  }
  expect_failures = [var.value_wo_version]
}

run "reject_fractional_revision" {
  command = plan
  variables {
    kv_value_wo      = { password = "dummy-kv-secret" }
    value_wo_version = 1.5
  }
  expect_failures = [var.value_wo_version]
}

run "legacy_key_value" {
  command = apply
  variables {
    kv_value = { username = "legacy" }
  }
  assert {
    condition     = output.value.username == "legacy" && aws_secretsmanager_secret_version.latest[0].secret_string_wo_version == null
    error_message = "A legacy key/value secret must still expose its decoded value."
  }
}

run "legacy_text_and_label" {
  command = apply
  variables {
    type       = "TEXT"
    text_value = "legacy"
    versions   = [{ text_value = "other", labels = ["EXAMPLE"] }]
  }
  assert {
    condition     = output.value == "legacy" && one(output.versions).value == "other"
    error_message = "Legacy text and labeled versions must retain their values."
  }
}

run "legacy_binary" {
  command = apply
  variables {
    type         = "BINARY"
    binary_value = "YWJj"
  }
  assert {
    condition     = output.value == "YWJj"
    error_message = "A legacy binary secret must retain its base64 value."
  }
}

run "no_value" {
  command = plan
  assert {
    condition     = length(aws_secretsmanager_secret_version.latest) == 0 && output.value == null
    error_message = "An empty secret must not create a current version."
  }
}
