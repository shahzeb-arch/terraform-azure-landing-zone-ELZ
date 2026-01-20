# 🚀 Azure Application Gateway – Terraform Module

Azure **Application Gateway** provides **Layer-7 (HTTP/HTTPS)** load balancing with advanced traffic routing based on **host headers, URL paths, and HTTP attributes**.
Unlike traditional load balancers (Layer-4), Application Gateway understands web traffic and enables **secure, scalable, and intelligent routing**.

This Terraform module helps you **quickly deploy a production-ready Application Gateway** with support for:

* ✅ Autoscaling (v2)
* ✅ Web Application Firewall (WAF)
* ✅ SSL termination & end-to-end TLS
* ✅ URL path-based routing
* ✅ Custom error pages
* ✅ Header & URL rewrite rules
* ✅ Azure Monitor & Log Analytics integration

---

## 🧠 Concept Overview

| Load Balancer Type      | OSI Layer                | Routing Capability  |
| ----------------------- | ------------------------ | ------------------- |
| Classic Load Balancer   | Layer 4 (TCP/UDP)        | IP + Port based     |
| **Application Gateway** | **Layer 7 (HTTP/HTTPS)** | Host, Path, Headers |

---

## 📦 Module Usage

### Provider Configuration

```hcl
provider "azurerm" {
  features {}
}
```

### User Assigned Managed Identity

```hcl
resource "azurerm_user_assigned_identity" "example" {
  resource_group_name = "rg-shared-westeurope-01"
  location            = "westeurope"
  name                = "appgw-api"
}
```

---

## 🧩 Application Gateway Module

```hcl
module "application-gateway" {
  source  = "kumarvna/application-gateway/azurerm"
  version = "1.1.0"

  resource_group_name  = "rg-shared-westeurope-01"
  location             = "westeurope"
  virtual_network_name = "vnet-shared-hub-westeurope-001"
  subnet_name          = "snet-appgateway"
  app_gateway_name     = "testgateway"
}
```

---

## 🎯 SKU – Which One to Use?

### ✅ Recommended: v2 SKU

| Feature                | v1 SKU | v2 SKU |
| ---------------------- | ------ | ------ |
| Autoscaling            | ❌      | ✅      |
| Zone Redundancy        | ❌      | ✅      |
| Static VIP             | ❌      | ✅      |
| AKS Ingress Controller | ❌      | ✅      |
| Key Vault Integration  | ❌      | ✅      |
| Rewrite Rules          | ❌      | ✅      |
| WAF v2                 | ❌      | ✅      |

### SKU Configuration

```hcl
sku = {
  name = "Standard_v2"
  tier = "Standard_v2"
}
```

### Autoscaling (v2 only)

```hcl
autoscale_configuration = {
  min_capacity = 1
  max_capacity = 15
}
```

---

## 🧱 Backend Address Pools

Routes requests to backend services (VMs, VMSS, App Services, IPs, FQDNs).

```hcl
backend_address_pools = [
  {
    name  = "bapool-fqdn"
    fqdns = ["example1.com", "example2.com"]
  },
  {
    name         = "bapool-ip"
    ip_addresses = ["1.2.3.4", "2.3.4.5"]
  }
]
```

---

## ⚙️ Backend HTTP Settings

Defines **how traffic is sent to backend services**.

```hcl
backend_http_settings = [
  {
    name            = "https-backend"
    enable_https    = true
    request_timeout = 30
    probe_name      = "health-probe-https"

    connection_draining = {
      enable_connection_draining = true
      drain_timeout_sec          = 300
    }
  }
]
```

---

## 🎧 HTTP / HTTPS Listeners

| Listener Type | Use Case         |
| ------------- | ---------------- |
| Basic         | Single domain    |
| Multi-site    | Multiple domains |

```hcl
http_listeners = [
  {
    name                 = "https-listener"
    ssl_certificate_name = "ssl-cert-01"
    host_name            = null
  }
]
```

---

## 🧭 Request Routing Rules

```hcl
request_routing_rules = [
  {
    name                       = "basic-rule"
    rule_type                  = "Basic"
    http_listener_name         = "https-listener"
    backend_address_pool_name  = "bapool-fqdn"
    backend_http_settings_name = "https-backend"
  }
]
```

---

## 🔐 SSL / TLS Configuration

### SSL Certificate

```hcl
ssl_certificates = [{
  name     = "ssl-cert-01"
  data     = "./keyBag.pfx"
  password = "P@$$w0rd123"
}]
```

### SSL Policy

```hcl
ssl_policy = {
  policy_type = "Predefined"
  policy_name = "AppGwSslPolicy20170401S" # TLS 1.2
}
```

---

## 🩺 Health Probes

```hcl
health_probes = [
  {
    name                = "health-probe-https"
    path                = "/"
    port                = 443
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3
  }
]
```

---

## 🧵 URL Path Based Routing

```hcl
url_path_maps = [
  {
    name                               = "url-map"
    default_backend_address_pool_name  = "bapool-fqdn"
    default_backend_http_settings_name = "https-backend"

    path_rules = [
      {
        name  = "api"
        paths = ["/api/*"]
        backend_address_pool_name  = "bapool-fqdn"
        backend_http_settings_name = "https-backend"
      }
    ]
  }
]
```

---

## ✏️ Rewrite Rule Set (v2 only)

* Modify headers
* Rewrite URLs
* Apply conditions

---

## 🛡️ Web Application Firewall (WAF v2)

```hcl
waf_configuration = {
  firewall_mode    = "Detection"
  rule_set_version = "3.1"
}
```

---

## 🎨 Custom Error Pages

```hcl
custom_error_configuration = [
  {
    status_code           = "HttpStatus403"
    custom_error_page_url = "https://example.blob.core.windows.net/403.html"
  }
]
```

---

## 🏷️ Tags & Naming Best Practices

```hcl
tags = {
  Environment = "dev"
  Project     = "demo"
  Owner       = "Shahzeb Khan"
}
```

---

## 📋 Requirements

| Tool      | Version   |
| --------- | --------- |
| Terraform | >= 0.13   |
| azurerm   | >= 2.59.0 |

---

## ✅ Final Recommendation

✔ Use **Standard_v2 or WAF_v2** only
✔ Prefer **autoscaling** over fixed capacity
✔ Integrate **Key Vault + Managed Identity**
✔ Enable **WAF (Prevention mode) for Production**

---

⭐ 