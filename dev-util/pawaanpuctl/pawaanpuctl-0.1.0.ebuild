# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit go-module

DESCRIPTION="Mottainai Pawaanpu command line client"
HOMEPAGE="https://github.com/MottainaiCI/mottainai-pawaanpu"
SRC_URI="https://api.github.com/repos/MottainaiCI/mottainai-pawaanpu/tarball/v0.1.0 -> mottainai-pawaanpu-0.1.0-7498ab4.tar.gz"
LICENSE="GPL-3"
SLOT="0"
KEYWORDS="*"
BDEPEND=">=dev-lang/go-1.26.0
	
"

post_src_unpack() {
	mv MottainaiCI-mottainai-pawaanpu-* ${S}
}
src_compile() {
	local ns="github.com/MottainaiCI/mottainai-pawaanpu/internal/version"
	local custom_ldflags=(
		"-X \"${ns}.BuildTime=$(date -u '+%Y-%m-%d %H:%M:%S %Z')\""
		"-X ${ns}.BuildCommit=7498ab4cca085031b5eb90e7a5ab2854a996a10f0e096a2d06d64894f02184af"
		"-X ${ns}.BuildGoVersion=$(go env GOVERSION)"
	)

	pushd "." >/dev/null || die
	CGO_ENABLED=0 go build \
		-ldflags "${custom_ldflags[*]}" \
		-o "${S}"/pawaanpuctl -v -x -mod=vendor ./cmd/pawaanpuctl || die
	popd >/dev/null || die
}
src_install() {
	dobin pawaanpuctl
	dodoc README.md
}


# vim: filetype=ebuild
