resource "oci_objectstorage_bucket" "bucket" {
  compartment_id = var.compartment_ocid
  namespace      = data.oci_objectstorage_namespace.ns.namespace
  name           = "paranauelabs-${var.environment}"
  access_type    = "NoPublicAccess"
  freeform_tags = {
    "Project"     = "paranauelabs"
    "Environment" = var.environment
    "ManagedBy"   = "Paranauê Labs"
  }
}

data "oci_objectstorage_namespace" "ns" {
  compartment_id = var.compartment_ocid
}