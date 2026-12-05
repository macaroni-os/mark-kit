# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7

DESCRIPTION="The Macaroni OS entities catalog of GID/UID"
HOMEPAGE="https://github.com/macaroni-os/entities-catalog"
SRC_URI="https://api.github.com/repos/macaroni-os/entities-catalog/tarball/refs/tags/v0.20261205 -> entities-catalog-0.20261205-ebf8d0a.tar.gz"
LICENSE="GPL-3.0"
SLOT="0"
KEYWORDS="*"
DEPEND="app-shells/bash
	|| (
	  app-misc/jq
	  app-misc/jq-bin
	)
	app-misc/yq3-bin
	
"

post_src_unpack() {
	mv macaroni-os-entities-catalog-* ${S}
}


src_compile() {
	:
}
src_install() {
	TARGET_DIR="${ED}"/usr/share/macaroni/entities/ \
	  bash scripts/generator.sh
}



# vim: filetype=ebuild
