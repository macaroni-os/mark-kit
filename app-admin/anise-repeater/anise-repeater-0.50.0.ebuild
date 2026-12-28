# Distributed under the terms of the GNU General Public License v2

EAPI=7
inherit systemd

DESCRIPTION="Macaroni OS Anise Repositories Repeater Tool"
HOMEPAGE="https://github.com/macaroni-os/anise"
SRC_URI="https://api.github.com/repos/macaroni-os/anise/tarball/v0.50.0 -> anise-repeater-0.50.0-e568ec5.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="*"
IUSE="systemd"
DEPEND="dev-lang/go"

post_src_unpack() {
	mv macaroni-os-anise-* ${S}
}

src_compile() {
	custom_ldflags=(
		"-X \"github.com/macaroni-os/anise/pkg/config.BuildTime=$(date -u '+%Y-%m-%d %H:%M:%S %Z')\""
		"-X github.com/macaroni-os/anise/pkg/config.BuildCommit=e568ec589f75fed1e4f920be410703fc4a6f4ade"
		"-X github.com/macaroni-os/anise/pkg/config.BuildGoVersion=$(go env GOVERSION)"
	)

	CGO_ENABLED=0 go build \
		-ldflags "${custom_ldflags[*]}" \
		-o anise-repeaters/anise-repeater/${PN} \
		-v -x -mod=vendor ./anise-repeaters/anise-repeater/ || die
}
src_install() {
keepdir /var/cache/anise-repeater/
	dobin anise-repeaters/anise-repeater/anise-repeater
	insinto /etc/anise/
	newins contrib/config/repeater.yaml repeater.yaml
	
	newconfd contrib/init/anise-repeater.confd anise-repeater
	if use systemd ; then
	  systemd_dounit contrib/init/anise-repeater.service
	else
	  newinitd contrib/init/anise-repeater.initd anise-repeater
	fi
	
}

# vim: filetype=ebuild
