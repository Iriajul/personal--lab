# personal-lab

Self-hosted homelab infra: Terraform provisions VMs on Proxmox, Ansible installs k3s across them, Kubernetes manifests deploy workloads (starting with a monolith-to-microservices rebuild of an existing project).

## Goal

Learn Terraform, Ansible, and Kubernetes hands-on by building real infrastructure on a nested Proxmox VE lab (running inside KVM/libvirt on this machine), before eventually porting the same Terraform config to AWS with a limited free-credit budget.

## Architecture

```
Ubuntu host
  └─ KVM/libvirt VM: nested Proxmox VE (192.168.122.10)
       └─ Terraform (bpg/proxmox provider) clones VMs from a cloud-init template
            └─ 3 VMs: k3s-master, k3s-worker1, k3s-worker2
                 └─ Ansible installs and configures k3s across them
                      └─ Kubernetes workloads (k8s/ manifests)
```

## Directory structure

```
personal-lab/
├── terraform/
│   └── proxmox/
│       └── modules/vm/    # reusable module: clone VM from cloud-init template
├── ansible/
│   ├── inventories/
│   ├── roles/
│   └── playbooks/
├── k8s/                    # Kubernetes manifests
└── docs/                   # architecture notes, decisions, what broke and why
```

## Status

Setup log so far: nested Proxmox VE installed and network-verified. VM provisioning and k3s install not yet started — in progress.

## Prerequisites

- Proxmox VE reachable with API access
- `terraform`, `ansible-playbook`, `ssh` key configured on the control machine

## Deploy

_TODO — filled in as each phase is built._
