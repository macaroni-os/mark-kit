# Distributed under the terms of the GNU General Public License v2

EAPI=7

DESCRIPTION="Macaroni OS Anise Repeaters Loader Tool"
HOMEPAGE="https://github.com/macaroni-os/anise"
SRC_URI="https://api.github.com/repos/macaroni-os/anise/tarball/v0.50.0 -> anise-repeaters-loader-0.50.0-e568ec5.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="*"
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
		-o anise-repeaters/anise-repeaters-loader/${PN} \
		-v -x -mod=vendor ./anise-repeaters/anise-repeaters-loader/ || die
}
src_install() {
dobin anise-repeaters/anise-repeaters-loader/anise-repeaters-loader
	
}

# vim: filetype=ebuild
