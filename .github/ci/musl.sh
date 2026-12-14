#!/bin/bash
set -euo pipefail

# Match rust-bin's libgcc provider to the stage's Clang to avoid building GCC.
version=$(clang -dumpversion)
slot=${version%%.*}
echo "=llvm-runtimes/libgcc-${slot}* ~amd64" > /etc/portage/package.accept_keywords/musl

# The glibc job covers the kernel module. Reuse Clang for userspace bindings.
echo "sys-fs/bcachefs-tools -dist-kernel -modules LLVM_SLOT: -* ${slot}" > /etc/portage/package.use/zz-musl
