package main

# --- AWS ---
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "aws_security_group"
    resource.change.after != null
    
    ingress := object.get(resource.change.after, "ingress", null)
    ingress != null
    is_array(ingress)
    rule := ingress[_]
    
    object.get(rule, "from_port", 0) <= 22
    object.get(rule, "to_port", 0) >= 22
    
    cidr := object.get(rule, "cidr_blocks", null)
    cidr != null
    is_array(cidr)
    cidr[_] == "0.0.0.0/0"
    
    msg := sprintf("❌ [%s] Regra de SSH aberta para 0.0.0.0/0 (AWS).", [resource.address])
}

# --- GCP ---
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "google_compute_firewall"
    resource.change.after != null
    
    allow_rules := object.get(resource.change.after, "allow", null)
    allow_rules != null
    is_array(allow_rules)
    rule := allow_rules[_]
    
    object.get(rule, "protocol", "") == "tcp"
    
    ports := object.get(rule, "ports", null)
    ports != null
    is_array(ports)
    port := ports[_]
    
    # Lista de portas proibidas
    ssh_ports := ["22", "22-22"]
    ssh_ports[_] == port
    
    sources := object.get(resource.change.after, "source_ranges", null)
    sources != null
    is_array(sources)
    sources[_] == "0.0.0.0/0"
    
    msg := sprintf("❌ [%s] Regra de SSH aberta para 0.0.0.0/0 (GCP).", [resource.address])
}

# --- AZURE ---
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "azurerm_network_security_group"
    resource.change.after != null
    
    rules := object.get(resource.change.after, "security_rule", null)
    rules != null
    is_array(rules)
    rule := rules[_]
    
    object.get(rule, "access", "") == "Allow"
    object.get(rule, "direction", "") == "Inbound"
    
    port := object.get(rule, "destination_port_range", "")
    open_ports := ["22", "*"]
    open_ports[_] == port
    
    source := object.get(rule, "source_address_prefix", "")
    open_sources := ["*", "0.0.0.0/0", "Internet"]
    open_sources[_] == source
    
    msg := sprintf("❌ [%s] Regra de SSH aberta para a Internet na NSG (Azure).", [resource.address])
}