# Unit Tests for tf-molecule-elasticache-redis-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose
# Run specific:  terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# Assertions target plan-KNOWN values only:
#   - the tf-label id ("eg-test-thing") that the child atoms use as the
#     ElastiCache subnet/parameter group name (a configured argument), and
#   - input pass-throughs (port).
# Computed attributes (arn, id, endpoints) are unknown under a mock provider,
# so they are only asserted to be null in the disabled case.

mock_provider "aws" {}

variables {
  # tf-label identity
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module's own required input
  subnet_ids = ["subnet-0aaaa1111bbbb2222", "subnet-0cccc3333dddd4444"]

  # deterministic, plan-known inputs
  port               = 6379
  security_group_ids = ["sg-0123456789abcdef0"]
}

# ---------------------------------------------------------------------------
# Test: module creates the Redis molecule when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.subnet_group_name == "eg-test-thing"
    error_message = "Subnet group name should equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = output.parameter_group_name == "eg-test-thing"
    error_message = "Parameter group name should equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = output.port == 6379
    error_message = "Redis port should pass through as 6379."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.arn == null
    error_message = "ARN should be null when the module is disabled."
  }

  assert {
    condition     = output.subnet_group_name == null
    error_message = "Subnet group name should be null when the module is disabled."
  }
}
