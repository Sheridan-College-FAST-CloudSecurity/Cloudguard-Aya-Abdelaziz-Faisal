package terraform

violations contains msg if {
  msg := s3_unencrypted[_]
}

violations contains msg if {
  msg := ssh_open_to_world[_]
}

violations contains msg if {
  msg := missing_tags[_]
}

violations contains msg if {
  msg := rds_unencrypted[_]
}

default allow := false

allow if {
  count(violations) == 0
}


# Every bucket that has a separate encryption resource pointing at it
# (AWS provider v4+), e.g. "module.vpc.aws_s3_bucket.flow_logs".
encrypted_buckets contains addr if {
  walk(input.configuration, [path, node])
  node.type == "aws_s3_bucket_server_side_encryption_configuration"
  some ref in node.expressions.bucket.references
  startswith(ref, "aws_s3_bucket.")
  parts := split(ref, ".")
  addr := concat("", [module_prefix(path), parts[0], ".", parts[1]])
}

# ["root_module", "module_calls", "vpc", "module", ...]  ->  "module.vpc."
module_prefix(path) := concat("", [sprintf("module.%v.", [path[i + 1]]) | some i; path[i] == "module_calls"])

s3_unencrypted contains msg if {
  some rc in input.resource_changes
  rc.mode == "managed"
  rc.type == "aws_s3_bucket"
  rc.change.actions != ["delete"]
  not encrypted_buckets[rc.address]

  msg := sprintf("S3 bucket %v has no server-side encryption configuration", [rc.address])
}

ssh_open_to_world contains msg if {
  rc := resource_changes[_]
  rc.type == "aws_security_group"

  after := rc.change.after
  ingress := after.ingress[_]

  ingress.from_port <= 22
  ingress.to_port >= 22

  cidr := ingress.cidr_blocks[_]
  cidr == "0.0.0.0/0"

  msg := sprintf("Security group %v allows SSH from 0.0.0.0/0", [rc.address])
}

missing_tags contains msg if {
  rc := resource_changes[_]
  after := rc.change.after
  tags := after.tags
  not tags.Environment
  msg := sprintf("Resource %v is missing Environment tag", [rc.address])
}

missing_tags contains msg if {
  rc := resource_changes[_]
  after := rc.change.after
  tags := after.tags
  not tags.Owner
  msg := sprintf("Resource %v is missing Owner tag", [rc.address])
}


rds_unencrypted contains msg if {
  rc := resource_changes[_]
  rc.type == "aws_db_instance"
  after := rc.change.after
  not after.storage_encrypted
  msg := sprintf("RDS instance %v does not have storage encryption enabled", [rc.address])
}

rds_unencrypted contains msg if {
  rc := resource_changes[_]
  rc.type == "aws_rds_cluster"
  after := rc.change.after
  not after.storage_encrypted
  msg := sprintf("RDS cluster %v does not have storage encryption enabled", [rc.address])
}


resource_changes contains rc if {
  some i
  rc := input.resource_changes[i]
}

# ---------------------------------------------------------------
# CloudGuard additions (final project)
# ---------------------------------------------------------------

violations contains msg if {
  msg := ssh_rule_open_to_world[_]
}

violations contains msg if {
  msg := imdsv2_not_required[_]
}

# Same idea as ssh_open_to_world, for separate rule resources
# (our modules use aws_vpc_security_group_ingress_rule instead of inline ingress blocks)
ssh_rule_open_to_world contains msg if {
  rc := resource_changes[_]
  rc.type == "aws_vpc_security_group_ingress_rule"
  rc.change.actions != ["delete"]

  after := rc.change.after
  after.from_port <= 22
  after.to_port >= 22
  after.cidr_ipv4 == "0.0.0.0/0"

  msg := sprintf("Security group rule %v allows SSH from 0.0.0.0/0", [rc.address])
}

# CloudGuard rule: EC2 instances and launch templates must require IMDSv2
imdsv2_not_required contains msg if {
  rc := resource_changes[_]
  rc.type in {"aws_instance", "aws_launch_template"}
  rc.change.actions != ["delete"]
  not imdsv2_required(rc.change.after)

  msg := sprintf("%v does not require IMDSv2 (metadata_options.http_tokens must be \"required\")", [rc.address])
}

imdsv2_required(after) if {
  after.metadata_options[_].http_tokens == "required"
}
