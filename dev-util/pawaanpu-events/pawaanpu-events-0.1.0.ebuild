# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit go-module systemd user

DESCRIPTION="Mottainai Pawaanpu events to webhooks and message brokers"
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
src_compile() {
	local ns="github.com/MottainaiCI/mottainai-pawaanpu/internal/version"
	local custom_ldflags=(
		"-X \"${ns}.BuildTime=$(date -u '+%Y-%m-%d %H:%M:%S %Z')\""
		"-X ${ns}.BuildCommit=7498ab4cca085031b5eb90e7a5ab2854a996a10f0e096a2d06d64894f02184af"
		"-X ${ns}.BuildGoVersion=$(go env GOVERSION)"
	)

	pushd "integrations/pawaanpu-events" >/dev/null || die
	CGO_ENABLED=0 go build \
		-ldflags "${custom_ldflags[*]}" \
		-o "${S}"/pawaanpu-events -v -x -mod=vendor ./cmd/pawaanpu-events || die
	popd >/dev/null || die
}
pkg_setup() {
	enewgroup mottainai-pawaanpu
	enewuser mottainai-pawaanpu -1 -1 /dev/null mottainai-pawaanpu
}
src_install() {
	dobin pawaanpu-events
	dodoc README.md

	insinto /etc/mottainai-pawaanpu
	newins configs/events.yml events.yml.example
	insinto /etc/logrotate.d
	doins contrib/logrotate/pawaanpu-events

	if use systemd ; then
		# The instance of the template pawaanpu@.service: every package
		# has its own file.
		systemd_newunit contrib/systemd/pawaanpu@.service pawaanpu@events.service
	else
		newinitd contrib/openrc/pawaanpu-component.initd pawaanpu-events
	fi
}


# vim: filetype=ebuild
