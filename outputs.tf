output "node_public_ips" {
  description = "IPs públicas nodos Node.js"
  value = {
    nodo1 = module.app.public_ips[0]
    nodo2 = module.app.public_ips[1]
  }
}

output "node_private_ips" {
  description = "IPs privadas nodos Node.js"
  value = {
    nodo1 = module.app.private_ips[0]
    nodo2 = module.app.private_ips[1]
  }
}

output "alb_dns" {
  description = "DNS Balanceador de Carga"
  value       = aws_lb.mean_alb.dns_name
}

output "mongodb_nat_ip" {
  description = "IP pública NAT Gateway MongoDB (pública simulada)"
  value       = aws_instance.mongodb.public_ip # Sin NAT real
}
