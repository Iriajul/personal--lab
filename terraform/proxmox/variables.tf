variable "proxmox_api_url" {
  description = "Proxmox API endpoint, e.g. https://192.168.122.10:8006/api2/json"
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox API token, format: terraform@pve!provider=<secret>"
  type        = string
  sensitive   = true
}

variable "template_vm_id" {
  description = "VMID of the cloud-init template to clone from"
  type        = number
  default     = 9001
}

variable "target_node" {
  description = "Proxmox node name to deploy VMs on"
  type        = string
  default     = "pve-nested"
}

variable "ssh_public_key" {
  description = "SSH public key injected into cloned VMs via cloud-init"
  type        = string
}
