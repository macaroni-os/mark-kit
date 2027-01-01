# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit go-module systemd user

DESCRIPTION="Mottainai Pawaanpu daemon to run commands on virtual machines, containers and hosts"
HOMEPAGE="https://github.com/MottainaiCI/mottainai-pawaanpu"
SRC_URI="https://api.github.com/repos/MottainaiCI/mottainai-pawaanpu/tarball/v0.1.0 -> mottainai-pawaanpu-0.1.0-7498ab4.tar.gz"
LICENSE="GPL-3"
SLOT="0"
KEYWORDS="*"
IUSE="systemd"
BDEPEND=">=dev-lang/go-1.26.0
	
"

post_src_unpack() {
	mv MottainaiCI-mottainai-pawaanpu-* ${S}
}
pkg_setup() {
	enewgroup mottainai-pawaanpu
	enewuser mottainai-pawaanpu -1 -1 /dev/null mottainai-pawaanpu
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
		-o "${S}"/mottainai-pawaanpu -v -x -mod=vendor ./cmd/mottainai-pawaanpu || die
	popd >/dev/null || die
}

src_install() {
	dobin mottainai-pawaanpu
	dodoc README.md

	insinto /etc/mottainai-pawaanpu
	newins configs/mottainai-pawaanpu.yml config.yml.example
	keepdir /etc/mottainai-pawaanpu/profiles
	diropts -m0700
	keepdir /etc/mottainai-pawaanpu/tls
	diropts
	insinto /etc/logrotate.d
	doins contrib/logrotate/mottainai-pawaanpu

	if use systemd ; then
		systemd_dounit contrib/systemd/mottainai-pawaanpu.service
		systemd_dounit contrib/systemd/pawaanpu-provision.service
	else
		newconfd contrib/openrc/mottainai-pawaanpu.confd mottainai-pawaanpu
		newinitd contrib/openrc/mottainai-pawaanpu.initd mottainai-pawaanpu
	fi
}


# vim: filetype=ebuild
