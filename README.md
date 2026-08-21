# personal-lab

Self-hosted homelab infra: Terraform provisions VMs on Proxmox, Ansible bootstraps a kubeadm Kubernetes cluster across them (starting with a monolith-to-microservices rebuild of an existing project).

## Goal

Learn Terraform, Ansible, and Kubernetes hands-on by building real infrastructure on a nested Proxmox VE lab (running inside KVM/libvirt on this machine), before eventually porting the same Terraform config to AWS with a limited free-credit budget.

## Architecture

```
Ubuntu host
  └─ KVM/libvirt VM: nested Proxmox VE (192.168.122.10)
       └─ Terraform (bpg/proxmox provider) clones VMs from a cloud-init template
            └─ 2 VMs: k8s-master, k8s-worker-1
                 └─ Ansible installs containerd + bootstraps kubeadm + Cilium CNI
                      └─ Kubernetes workloads
```

## Directory structure

```
personal-lab/
├── terraform/
│   └── proxmox/            # clones VMs from the cloud-init template (VMID 9000)
└── ansible/
    ├── inventories/lab/     # k8s-master (192.168.122.20), k8s-worker-1 (192.168.122.21)
    ├── roles/
    │   ├── common/          # qemu-guest-agent, /etc/hosts templating
    │   ├── hardening/        # SSH key-only auth, unattended-upgrades
    │   ├── containerd/       # container runtime prerequisites + install
    │   ├── kubeadm/          # kubelet/kubeadm/kubectl install
    │   ├── k8s_init/         # master: kubeadm init, kubeconfig, Cilium CNI
    │   └── k8s_join/         # worker: kubeadm join
    └── playbooks/
        ├── prepare-nodes.yml     # common + hardening + containerd
        └── bootstrap-cluster.yml # kubeadm install + cluster init + Cilium + worker join
```

## Status

Working 2-node kubeadm cluster (`k8s-master` + `k8s-worker-1`), Cilium CNI installed and verified with a real test deployment. Terraform provisioning and Ansible configuration both fully working end to end.

## Prerequisites

- Proxmox VE reachable with API access
- `terraform`, `ansible-playbook`, `ssh` key configured on the control machine

## Deploy

```bash
cd terraform/proxmox
terraform init
terraform apply

cd ../../ansible
ansible all -m ping
ansible-playbook playbooks/prepare-nodes.yml
ansible-playbook playbooks/bootstrap-cluster.yml
```

Then, from the master:
```bash
ssh ubuntu@192.168.122.20
kubectl get nodes
```
