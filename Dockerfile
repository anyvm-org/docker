FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

# The QEMU set matches anyvm's own documented Linux dependencies, so every
# architecture the guests are published for can actually run in here:
# s390x (ubuntu, openeuler, rockylinux, almalinux), sparc64 (openbsd, netbsd)
# and the misc targets incl. loongarch64 (openeuler) used to be missing,
# which made those --arch values fail with "qemu-system-... not found"
# rather than anything diagnosable.
#
# Ubuntu 26.04 ships QEMU 10.2, which meets anyvm's minimum for riscv64
# (9.1), s390x and ppc64le (10.0), so those guests run on the system QEMU
# instead of anyvm's pinned builds, which exist for linux/amd64 only and so
# could not run in the arm64 image at all. loongarch64, sparc64 and armv7
# still get anyvm's pinned QEMU (no LoongArch firmware in 26.04, a patched
# sparc64 build, RISC OS's raspi machine), and anyvm replaces 26.04's
# aarch64 edk2 2025.11, which hangs under -cpu max, with its pinned 2024.02.
# On 26.04 qemu-system-riscv64 is only a virtual name with two providers
# (the regular and the -hwe package), which apt refuses to pick; the real
# package is qemu-system-riscv. python3 runs anyvm.py, so it is named here
# instead of arriving as another package's dependency.
RUN apt-get update && apt-get --no-install-recommends -y install \
    zstd \
    ovmf \
    xz-utils \
    qemu-utils \
    ca-certificates \
    python3 \
    qemu-system-x86 \
    qemu-system-arm \
    qemu-efi-aarch64 \
    rsync qemu-efi-riscv64 \
    qemu-system-riscv \
    qemu-system-ppc \
    qemu-system-s390x \
    qemu-system-sparc \
    qemu-system-misc \
    u-boot-qemu  \
    openssh-client \
    nfs-kernel-server \
    openssh-server dropbear

ENV ANYVM_VER=0.7.9

WORKDIR /anyvm.org
ENV WORKDIR=/anyvm.org

# Fetch the RELEASE ASSET, not raw.githubusercontent.com. Everything
# consumed across repository boundaries in this org is addressed as
# releases/download/v<version>/<file>, so the artifact and its version are
# a matched, reproducible pair; the raw path serves whatever the tag points
# at and is the same channel the *-vm actions were moved off. The asset is
# published by anyvm's release-asset.yml on every release and is
# byte-identical to the tagged source (verified by sha256 for v0.7.9).
ADD https://github.com/anyvm-org/anyvm/releases/download/v${ANYVM_VER}/anyvm.py ${WORKDIR}/anyvm.py


ADD entrypoint.sh ${WORKDIR}/entrypoint.sh
RUN chmod +x ${WORKDIR}/entrypoint.sh ${WORKDIR}/anyvm.py && mkdir -p /data

VOLUME [ "/data" ]

# Default SSH port mapping for anyvm VMs
EXPOSE 10022

# Default VNC port mapping for anyvm VMs
EXPOSE 5900

# Default Web VNC port mapping for anyvm VMs
EXPOSE 6080

# qemu monitor port
EXPOSE 7000


ENTRYPOINT ["/anyvm.org/entrypoint.sh"]
CMD ["/bin/bash"]

