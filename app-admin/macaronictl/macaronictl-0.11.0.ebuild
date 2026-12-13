# Distributed under the terms of the GNU General Public License v2

EAPI=7
inherit go-module

DESCRIPTION="Macaroni OS Knife"
HOMEPAGE="https://github.com/macaroni-os/macaronictl"
SRC_URI="https://api.github.com/repos/macaroni-os/macaronictl/tarball/v0.11.0 -> macaronictl-0.11.0-685fa63.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="*"
DEPEND="dev-lang/go"
BDEPEND="compress? ( app-arch/upx-bin )"
IUSE="+compress"

post_src_unpack() {
	mv macaroni-os-macaronictl-* ${S}
}

src_compile() {
	custom_ldflags=(
		"-X \"github.com/macaroni-os/macaronictl/cmd.BuildTime=$(date -u '+%Y-%m-%d %H:%M:%S %Z')\""
		"-X github.com/macaroni-os/macaronictl/cmd.BuildCommit=685fa63147f8c26ef39d82e5970377afa6ba681a"
		"-X github.com/macaroni-os/macaronictl/cmd.BuildGoVersion=$(go env GOVERSION)"
	)

	CGO_ENABLED=0 go build \
		-ldflags "${custom_ldflags[*]}" \
		-o ${PN} -v -x -mod=vendor . || die
	if use compress ; then
		upx --brute -1 ${PN} || die
	fi
}

src_install() {
	dobin "${PN}"
	dodoc README.md
	insinto /usr/share/macaroni/browsers/
	newins "${S}"/contrib/browsers-catalog/macaroni.yml catalog
	insinto /etc/macaroni/kernels-profiles/
	doins "${S}"/contrib/kernel-profiles/debian.yml
	doins "${S}"/contrib/kernel-profiles/macaroni.yml
	doins "${S}"/contrib/kernel-profiles/macaroni-zen.yml
	insinto /usr/share/macaroni/pam/templates/
	for f in "${S}"/contrib/pam/templates/{defs.inc,uses.yaml} ; do
	  doins "${f}"
	done
	insinto /usr/share/macaroni/pam/templates/pam.d/
	for f in "${S}"/contrib/pam/templates/pam.d/*.tmpl ; do
	  doins "${f}"
	done
	
}

# vim: filetype=ebuild
