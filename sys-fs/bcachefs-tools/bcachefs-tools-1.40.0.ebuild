# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {20..23} )
MODULES_INITRAMFS_IUSE=+initramfs
MODULES_KERNEL_MIN=6.16
MODULES_OPTIONAL_IUSE=+modules
RUST_MIN_VER="1.89.0"
VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/kentoverstreet.asc

inherit cargo linux-mod-r1 llvm-r2 shell-completion sysroot unpacker verify-sig

DESCRIPTION="Tools for bcachefs"
HOMEPAGE="https://bcachefs.org/"
MY_P=${PN}-vendored-${PV}
SRC_URI="
	https://evilpiepirate.org/bcachefs-tools/${MY_P}.tar.zst
	verify-sig? ( https://evilpiepirate.org/bcachefs-tools/${MY_P}.tar.sign )
"

LICENSE="GPL-2"
# Dependent crate licenses
LICENSE+=" 0BSD Apache-2.0 BSD Boost-1.0 ISC MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="test"

RDEPEND="
	app-arch/lz4:=
	app-arch/zstd:=
	>=dev-libs/userspace-rcu-0.14:=
	sys-apps/util-linux
	virtual/zlib:=
"
DEPEND="${RDEPEND}"
BDEPEND="
	$(unpacker_src_uri_depends)
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
	')
	virtual/pkgconfig
	modules? (
		dev-util/bindgen
		|| (
			>=dev-lang/rust-bin-${RUST_MIN_VER}:*[rust-src]
			>=dev-lang/rust-${RUST_MIN_VER}:*[rust-src]
		)
	)
	verify-sig? ( >=sec-keys/openpgp-keys-kentoverstreet-20241012 )
"

pkg_setup() {
	llvm-r2_pkg_setup
	# Kernels without compatible Rust support use the bundled Rust bindings.
	use modules && local RUST_REQ_USE=rust-src
	rust_pkg_setup

	local CONFIG_CHECK="
		!BCACHEFS_FS BLOCK THREAD_INFO_IN_TASK EXPORTFS CRC32 CRC64
		FS_POSIX_ACL LZ4_COMPRESS LZ4_DECOMPRESS LZ4HC_COMPRESS
		ZLIB_DEFLATE ZLIB_INFLATE ZSTD_COMPRESS ZSTD_DECOMPRESS
		CRYPTO_LIB_SHA256 CRYPTO_LIB_CHACHA CRYPTO_LIB_POLY1305
		KEYS XXHASH SYMBOLIC_ERRNAME
	"
	linux-mod-r1_pkg_setup
}

src_unpack() {
	if use verify-sig; then
		# The detached signature covers the uncompressed archive.
		zstd -dc < "${DISTDIR}/${MY_P}.tar.zst" > "${T}/${MY_P}.tar" || die
		verify-sig_verify_detached "${T}/${MY_P}.tar" "${DISTDIR}/${MY_P}.tar.sign"
		unpack "${T}/${MY_P}.tar"
	else
		unpacker "${MY_P}.tar.zst"
	fi
	cargo_gen_config
}

src_compile() {
	# The vendored release replaces upstream's .cargo/config.toml,
	# dropping the per-crate opt-in to unstable kernel Rust features.
	local -x RUSTC_BOOTSTRAP=bcachefs_kernel,bcachefs_errno,bcachefs_vstructs
	# Cargo.toml still reports 1.39.7 in the 1.40.0 release.
	export BCACHEFS_VERSION=${PV}
	cargo_src_compile --frozen --bin bcachefs

	local shell
	for shell in bash fish zsh; do
		sysroot_try_run_prefixed "$(cargo_target_dir)/bcachefs" completions "${shell}" \
			> "${shell}.completion" || die
	done

	if use modules; then
		unset RUSTC_BOOTSTRAP
		local module_dir=${WORKDIR}/module
		cargo_env "${CARGO}" run --frozen -p bcachefs-dkms -- \
			"${module_dir}" "BCACHEFS_VERSION=${PV}" || die

		# Always build from source. Disable the upstream prebuilt module lookup.
		local modargs=( KDIR="${KV_OUT_DIR}" BCACHEFS_SIGNING_CA=/dev/null )
		local modlist=( "bcachefs=:${module_dir}:${module_dir}/src/fs/bcachefs:default" )
		linux-mod-r1_src_compile
	fi
}

src_install() {
	into /
	dosbin "$(cargo_target_dir)/bcachefs"

	local helper
	for helper in fsck mkfs mount; do
		dosym bcachefs "/sbin/${helper}.bcachefs"
		dosym bcachefs "/sbin/${helper}.fuse.bcachefs"
		dosym bcachefs "/sbin/${helper}.fuseblk.bcachefs"
	done

	newbashcomp bash.completion bcachefs
	newfishcomp fish.completion bcachefs.fish
	newzshcomp zsh.completion _bcachefs
	doman bcachefs.8

	linux-mod-r1_src_install
}
