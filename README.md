<div align="center">
  <h1>AnyVM Docker</h1>
  <p><strong>Spin up disposable VMs for any OS target, instantly inside Docker.</strong></p>

  [![Build and Publish Docker Image](https://github.com/anyvm-org/docker/actions/workflows/docker-build.yml/badge.svg)](https://github.com/anyvm-org/docker/actions/workflows/docker-build.yml)
  [![License](https://img.shields.io/github/license/anyvm-org/docker)](https://github.com/anyvm-org/docker/blob/main/LICENSE)
</div>

<hr />

AnyVM Docker allows you to run full operating systems (FreeBSD, OpenBSD, NetBSD, Haiku, etc.) inside a Docker container using QEMU. It's perfect for testing, CI/CD, and "throwaway" development environments.

## 🚀 Quick Start

Run a FreeBSD VM instantly:
```bash
docker run --rm -it ghcr.io/anyvm-org/anyvm --os freebsd
```
> [!TIP]
> Replace `--os freebsd` with your desired OS (e.g., `openbsd`, `netbsd`, `haiku`).

---

## ✨ Features

- **Multi-Arch & Multi-OS**: Supports x86_64, ARM64, and RISC-V targets.
- **Persistent Storage**: Cache downloaded images to avoid re-downloads.
- **Automatic Port Discovery**: Automatically detects and mounts host folders.
- **KVM Support**: Hardware acceleration if the host supports it.
- **VNC & Web Access**: Built-in VNC and noVNC (Web) access.
- **Integrated SSH**: Automatic SSH daemon for easy VM interaction.

---

## 🛠️ Common Scenarios

### 📁 1. Mount Host Folder into VM
Share files between your host and the guest VM.
```bash
mkdir -p workspace
docker run --rm -it \
  -v $(pwd)/workspace:/mnt/host \
  ghcr.io/anyvm-org/anyvm --os freebsd
```

### 💾 2. Persistent Image Storage
Cache VM images in a host directory to save bandwidth and time.
```bash
docker run --rm -it \
  -v $(pwd)/anyvm-data:/data \
  ghcr.io/anyvm-org/anyvm --os freebsd
```

### 🌐 3. Expose Ports & Forward Traffic
Access VM services from your host machine.
```bash
docker run --rm -it \
  -p 10022:10022 -p 8080:8080 \
  ghcr.io/anyvm-org/anyvm --os freebsd -p 8080:80
```
*The first `-p` publishes container port 8080; the second `-p` (after image name) forwards container 8080 to VM port 80.*

### ⚡ 4. Enable KVM Acceleration
Significantly improve performance if your host supports KVM.
```bash
docker run --rm -it \
  --device /dev/kvm:/dev/kvm:rw \
  ghcr.io/anyvm-org/anyvm --os freebsd
```

---

## 🔌 Exposed Ports

The container exposes several ports by default for convenience:

| Port | Service | Description |
|:---:|:---|:---|
| `10022` | **SSH** | Connect via `ssh -p 10022 root@localhost` |
| `6080` | **Web VNC** | Access GUI via browser at `http://localhost:6080` |
| `5900` | **VNC** | Access GUI via VNC client |
| `7000` | **Monitor** | Access QEMU Monitor console |

---

## ⌨️ Advanced: Direct Commands
Use `--` to execute a command inside the VM directly via SSH after boot.
```bash
docker run --rm -it ghcr.io/anyvm-org/anyvm --os freebsd -- uname -a
```

---

## 📖 More Information
For a full list of supported operating systems and advanced options, please visit the [AnyVM Main Repository](https://github.com/anyvm-org/anyvm).

## Docker Hub publishing (optional)

GHCR publishing stays enabled on every branch push and published release.
To also publish `YOUR_DOCKER_ID/anyvm` to Docker Hub:

1. Create a free Docker Personal account and a **public** `anyvm` repository in your personal namespace.
2. Create a [personal access token](https://docs.docker.com/security/access-tokens/personal-access-tokens/)
   with **Repo Read & Write**, not Delete, and an expiration date. Leave Cloud Sandboxes access off.
3. In this GitHub repository, open **Settings > Secrets and variables > Actions**.
   Under **Secrets**, add `DOCKERHUB_USERNAME` (your Docker ID) and `DOCKERHUB_TOKEN` (the PAT).
   Under **Variables**, add `DOCKERHUB_ENABLED` with the value `true`.

Docker Hub publishing runs only on default-branch pushes and published releases.
Both registries receive the same `linux/amd64` and `linux/arm64` build and tag rules:
the branch name on pushes, the release tag plus `latest` on releases.
Before the first release, use `docker pull YOUR_DOCKER_ID/anyvm:main`
(replace `main` if your default branch differs).
Missing credentials fail the opted-in run explicitly; without opt-in, GHCR works as before.

Enable account 2FA, keep credentials out of issues and logs, and rotate the PAT before
it expires. Personal PATs apply to **all repositories your account can access**, not
just `anyvm`; use an account with minimal repository access. Public images are
visible to everyone, so never bake secrets or private files into the image.

[Docker Personal limits](https://docs.docker.com/docker-hub/usage/): unlimited public
repositories, up to one private repository, and 200 authenticated pulls per six
hours; anonymous pulls are limited to 100 per IPv4 address or IPv6 /64 subnet per
six hours. Fair-use and abuse throttling still apply. Keep GHCR as an alternative
for high-volume consumers. Docker Hub's
[GitHub OIDC authentication](https://docs.docker.com/security/access-tokens/)
is not available for Docker Personal, so this free-account setup uses a PAT.

<div align="center">
  <br />
  <sub>Built with ❤️ by the AnyVM Team</sub>
</div>
