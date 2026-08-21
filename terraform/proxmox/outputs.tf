output "k8s_master_ip" {
  description = "Static IP of the kubeadm control-plane node"
  value       = "192.168.122.20"
}

output "k8s_worker_1_ip" {
  description = "Static IP of the first kubeadm worker node"
  value       = "192.168.122.21"
}
