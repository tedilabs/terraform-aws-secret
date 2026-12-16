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
      aws_secretsmanager_secret_version.latest[0].secret_binary == null
    )
    error_message = "The default KEY_VALUE type must use only the write-only argument."
  }

  assert {
    condition = (
      !issensitive(jsonencode(output.latest_version)) &&
      output.latest_version == {
        id     = aws_secretsmanager_secret_version.latest[0].version_id
        labels = aws_secretsmanager_secret_version.latest[0].version_stages
      }
    )
    error_message = "A write-only version must expose only its AWS version ID and staging labels."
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
      aws_secretsmanager_secret_version.latest[0].secret_string == null
    )
    error_message = "Changing the revision must keep the new text out of the regular secret string."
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
    condition = (
      issensitive(var.kv_value) &&
      jsondecode(aws_secretsmanager_secret_version.latest[0].secret_string).username == "legacy" &&
      aws_secretsmanager_secret_version.latest[0].secret_string_wo_version == null
    )
    error_message = "The regular key/value input must be sensitive and still write JSON."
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
    condition = (
      issensitive(var.text_value) && issensitive(var.versions) &&
      aws_secretsmanager_secret_version.latest[0].secret_string == "legacy" &&
      aws_secretsmanager_secret_version.versions[md5("other")].secret_string == "other"
    )
    error_message = "Text and labeled versions must keep their values and resource addresses with sensitive inputs."
  }
  assert {
    condition     = keys(one(output.versions)) == ["id", "labels"]
    error_message = "Versions must expose only AWS version IDs and labels."
  }
  assert {
    condition = (
      keys(output.latest_version) == keys(one(output.versions)) &&
      output.latest_version.id == aws_secretsmanager_secret_version.latest[0].version_id &&
      output.latest_version.labels == aws_secretsmanager_secret_version.latest[0].version_stages
    )
    error_message = "The latest version must have the same fields as additional versions and report its own metadata."
  }
  assert {
    condition = (
      !issensitive(jsonencode(output.versions)) &&
      one(output.versions).id == aws_secretsmanager_secret_version.versions[md5("other")].version_id &&
      output.arn == aws_secretsmanager_secret.this.arn &&
      one(one(output.versions).labels) == "EXAMPLE"
    )
    error_message = "The version metadata and top-level secret ARN must match the AWS resources."
  }
}

run "legacy_binary" {
  command = apply
  variables {
    type         = "BINARY"
    binary_value = "YWJj"
  }
  assert {
    condition     = issensitive(var.binary_value) && aws_secretsmanager_secret_version.latest[0].secret_binary == "YWJj"
    error_message = "The regular binary input must be sensitive and retain its base64 value."
  }
}

run "no_value" {
  command = plan
  assert {
    condition     = length(aws_secretsmanager_secret_version.latest) == 0 && output.latest_version == null
    error_message = "An empty secret must have no current version and return null for latest_version."
  }
}
