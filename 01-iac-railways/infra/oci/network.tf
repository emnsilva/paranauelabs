resource "oci_core_vcn" "vcn" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = ["10.5.0.0/16"]
  display_name   = "vcn-${var.environment}"
  dns_label      = "vcn${var.environment}"
  freeform_tags = {
    "Project"     = "paranauelabs"
    "Environment" = var.environment
    "ManagedBy"   = "Paranauê Labs"
  }
}

resource "oci_core_internet_gateway" "igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "igw-${var.environment}"
  enabled        = true
  freeform_tags = {
    "Project"     = "paranauelabs"
    "Environment" = var.environment
    "ManagedBy"   = "Paranauê Labs"
  }
}

resource "oci_core_route_table" "rt" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "rt-${var.environment}"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.igw.id
  }
  freeform_tags = {
    "Project"     = "paranauelabs"
    "Environment" = var.environment
    "ManagedBy"   = "Paranauê Labs"
  }
}

resource "oci_core_security_list" "sl" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "sl-${var.environment}"

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    description = "Allow all egress"
  }
  freeform_tags = {
    "Project"     = "paranauelabs"
    "Environment" = var.environment
    "ManagedBy"   = "Paranauê Labs"
  }
}

resource "oci_core_subnet" "private" {
  compartment_id    = var.compartment_ocid
  vcn_id            = oci_core_vcn.vcn.id
  cidr_block        = "10.5.1.0/24"
  display_name      = "subnet-private-${var.environment}"
  route_table_id    = oci_core_route_table.rt.id
  security_list_ids = [oci_core_security_list.sl.id]
  freeform_tags = {
    "Project"     = "paranauelabs"
    "Environment" = var.environment
    "ManagedBy"   = "Paranauê Labs"
  }
}