terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "0.8.3"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

# базовый образ
resource "libvirt_volume" "base" {
  name   = "ubuntu-base.qcow2"
  pool   = "default"
  source = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  format = "qcow2"
}

# диск ВМ на основе базового образа
resource "libvirt_volume" "disk" {
  name           = "vm1.qcow2"
  pool           = "default"
  base_volume_id = libvirt_volume.base.id
  size           = 10 * 1024 * 1024 * 1024  # 10 ГБ
}

resource "libvirt_cloudinit_disk" "init" {
  name      = "vm1-init.iso"
  pool      = "default"
  user_data = <<-EOF
    #cloud-config
    password: ubuntu
    chpasswd: { expire: false }
    ssh_pwauth: true
  EOF
}

resource "libvirt_domain" "vm1" {
  name      = "vm1"
  memory    = 2048
  vcpu      = 2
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