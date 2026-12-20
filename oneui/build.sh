#!/bin/bash
# Build the kernel of the One UI port for POCO F5 (marble).
#
#   oneui/build.sh [output directory]        default: ../out
#
# Needs: bc flex bison cpio pahole (dwarves) make gcc curl, libssl-dev, libelf-dev, about 20 GB of disk space.
# The compiler is downloaded next to the source tree (or set CLANG=<dir with bin/clang>).
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
O=$(realpath -m "${1:-$SRC/../out}")
CLANG_VER=r510928
CLANG_REV=62dc563017359bca29c4a08f5f27d8ecae763462   # branch main-kernel-build-2024
CLANG=${CLANG:-$(realpath -m "$SRC/../clang-$CLANG_VER")}

if [ ! -x "$CLANG/bin/clang" ]; then
  mkdir -p "$CLANG"
  curl -sSf "https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/$CLANG_REV/clang-$CLANG_VER.tar.gz" |
    tar xz -C "$CLANG"
fi
export PATH="$CLANG/bin:$PATH"

mkdir -p "$O"
cp "$SRC/oneui/marble.config" "$O/.config"
# The symbols kept for vendor modules (CONFIG_UNUSED_KSYMS_WHITELIST): all Android symbol lists of the tree
cat $(ls "$SRC"/android/abi_gki_aarch64* | grep -v '\.stg') "$SRC/android/abi_gki_protected_exports_aarch64" |
  sed -e 's/#.*//' -e '/^\[/d' -e 's/[[:space:]]//g' -e '/^$/d' | sort -u > "$O/abi_symbollist.raw"

export KBUILD_BUILD_USER=oneui-port KBUILD_BUILD_HOST=marble KBUILD_BUILD_VERSION=1
export KBUILD_BUILD_TIMESTAMP="Wed Dec 16 13:46:07 2026 +0900"   # date of the base commit
export KCFLAGS=-D__ANDROID_COMMON_KERNEL__
# The release string is complete in CONFIG_LOCALVERSION. LOCALVERSION_AUTO has to stay enabled, because
# MODULE_SCMVERSION depends on it and changes struct module; without git it does not append anything.
export GIT_DIR=/nonexistent
make -C "$SRC" O="$O" ARCH=arm64 LLVM=1 LLVM_IAS=1 olddefconfig
make -C "$SRC" O="$O" ARCH=arm64 LLVM=1 LLVM_IAS=1 -j"$(nproc)" Image modules
ls -l "$O/arch/arm64/boot/Image"
