resource "oci_objectstorage_bucket" "bucket" {
  compartment_id = var.compartment_ocid
  namespace      = data.oci_objectstorage_namespace.ns.namespace
  name           = "paranauelabs-${var.environment}"
  access_type    = "NoPublicAccess"
}

data "oci_objectstorage_namespace" "ns" {
  compartment_id = var.compartment_ocid
}