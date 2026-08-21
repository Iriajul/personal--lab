# personal-lab

A self-hosted Kubernetes homelab: Terraform provisions VMs on Proxmox, Ansible bootstraps a kubeadm cluster with Cilium networking on top of them — built to learn infrastructure-as-code and Kubernetes hands-on, with a real environment instead of a managed cloud service doing the hard parts for me.

**Why Proxmox instead of AWS/EKS:** free, unlimited iteration — I could break the cluster and rebuild it as many times as needed without a cloud bill. The whole thing runs nested inside a single KVM VM on my own machine.

## What's actually running

A working 2-node kubeadm cluster (`k8s-master` + `k8s-worker-1`), Cilium CNI installed and verified with a real scheduled deployment (not just `kubectl get nodes` saying `Ready` — an actual `nginx` pod running with a live pod-network IP).

```
Ubuntu host
  └─ nested Proxmox VE (KVM/libvirt)
       └─ Terraform clones VMs from a cloud-init template, assigns static IPs via cloud-init
            └─ k8s-master + k8s-worker-1
                 └─ Ansible: containerd → kubeadm/kubelet/kubectl → kubeadm init → Cilium → kubeadm join
```

## Problems I actually hit and fixed

The value in a homelab like this is less "it worked first try" and more what broke along the way and why. A few worth mentioning:

- **Cloud-init silently not configuring networking.** Cloning a VM from a template without explicitly setting `ipconfig0` leaves the network interface administratively down — no error, it just never comes up. Traced this by checking `ip addr` inside the guest and finding no netplan config had even been generated.
- **LVM thin-pool sizing.** Resizing a template's disk and cloning multiple VMs produced a "provisioned size exceeds pool" warning — turned out to be expected thin-provisioning behavior, not a real problem, but required actually reading `pvesm status`/`lvs` output to tell the difference between "virtual overcommit" and "about to run out of real disk."
- **Terraform's Proxmox token missing guest-agent permissions.** `terraform apply` succeeded but threw a 403 trying to read back the VM's IP via the QEMU guest agent — fixed by extending the Proxmox RBAC role, which clarified that API permissions live entirely outside Terraform's own config, on the Proxmox side.
- **`kubeadm init` failing on `conntrack not found`.** A prerequisite (`conntrack`, `socat`, `ebtables`, `ethtool`) that isn't part of the Kubernetes apt repo and is easy to miss in quick-start guides — caught at the preflight stage, before any actual cluster state was created.

## Stack

- **Terraform** (`bpg/proxmox` provider) — VM provisioning, cloud-init static IP + SSH key injection
- **Ansible** — roles for base hardening, containerd, and a 3-phase kubeadm bootstrap (install tooling → init control-plane → join worker), using `hostvars` to pass the join token between plays without manual copy-pasting
- **Cilium** — chosen over Calico/Flannel for its network-policy model (L3-L7 aware, not just IP/port) and Hubble observability, since the next phase of this project is deploying a decomposed microservices app where service-to-service traffic control actually matters

## Repo layout

```
terraform/proxmox/    # VM provisioning
ansible/
  roles/              # common, hardening, containerd, kubeadm, k8s_init, k8s_join
  playbooks/          # prepare-nodes.yml, bootstrap-cluster.yml
```

## Running it

```bash
cd terraform/proxmox && terraform init && terraform apply
cd ../../ansible
ansible-playbook playbooks/prepare-nodes.yml
ansible-playbook playbooks/bootstrap-cluster.yml
```

## What's next

Decomposing an existing monolith (auth, payment, booking, messaging, notifications) into microservices and deploying it onto this cluster — then porting the same Terraform config to AWS EC2 (self-managed kubeadm, not EKS, to avoid burning a limited free-tier credit on a $73/month control-plane fee).
