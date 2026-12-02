terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "0.8.3"
    }
  }
}

provider "libvirt" {
  uri = "qemu+tcp://localhost:16509/system"
}

resource "libvirt_volume" "disk" {
  name             = "vm1.qcow2"
  pool             = "default"
  base_volume_name = "ubuntu-noble.qcow2"
  base_volume_pool = "default"
  size             = 10 * 1024 * 1024 * 1024
}

resource "libvirt_cloudinit_disk" "init" {
  name      = "vm1-init.iso"
  pool      = "default"
  user_data = <<-EOF
    #cloud-config
    users:
      - name: ubuntu
        sudo: ALL=(ALL) NOPASSWD:ALL
        shell: /bin/bash
        ssh_authorized_keys:
          - ${jsonencode(trimspace(file("~/.ssh/id_ed25519.pub")))}
  EOF
}

resource "libvirt_domain" "vm1" {
  name      = "vm1"
  memory    = 1024
  vcpu      = 1
  cloudinit = libvirt_cloudinit_disk.init.id

  disk {
    volume_id = libvirt_volume.disk.id
  }

  network_interface {
    network_name   = "default"
    wait_for_lease = true
  }

  console {
    type        = "pty"
    target_port = "0"
  }
}

output "ip" {
  value = libvirt_domain.vm1.network_interface[0].addresses
}