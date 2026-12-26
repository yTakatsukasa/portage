# Copyright 2026
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 qmake-utils xdg

DESCRIPTION="The X2Go Qt6 client (experimental upstream port)"
HOMEPAGE="https://www.x2go.org/ https://github.com/usergeorge/x2goclient"
EGIT_REPO_URI="https://github.com/usergeorge/x2goclient.git"
EGIT_BRANCH="qt6_port"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS=""
IUSE=""

DEPEND="
	dev-qt/qtbase:6[gui,network,ssl,X]
	dev-qt/qtsvg:6
	net-libs/libssh:=[sftp]
	net-nds/openldap:=
	net-print/cups:=
	x11-libs/libX11
	x11-libs/libXpm
"
RDEPEND="
	${DEPEND}
	net-misc/nx
	net-misc/openssh
	x11-apps/xauth
"
BDEPEND="
	dev-qt/qtbase:6
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	local lrelease ts
	lrelease=$(qt_get_broot_binary 6 lrelease) || die

	# Compile the translations into the source tree before rcc processes them.
	# Passing .ts files explicitly also works with newer Qt6 lrelease versions.
	local -a translations=( res/i18n/x2goclient_*.ts )
	[[ -f ${translations[0]} ]] || die "No X2Go translation files found"
	for ts in "${translations[@]}"; do
		"${lrelease}" "${ts}" -qm "${ts%.ts}.qm" || die "lrelease failed: ${ts}"
	done

	mkdir -p client_build || die
	cd client_build || die
	# eqmake6 supplies Gentoo's compiler, toolchain and qmake flags.
	eqmake6 ../x2goclient.pro "QMAKE_LRELEASE=${lrelease}" CONFIG+=release
}

src_compile() {
	emake -C client_build
}

src_install() {
	dobin client_build/x2goclient

	insinto /usr/share/applications
	doins desktop/x2goclient.desktop
	insinto /usr/share/mime/packages
	doins mime/x-x2go.xml

	local size
	for size in 16 32 64 128; do
		insinto /usr/share/icons/hicolor/${size}x${size}/apps
		doins "res/img/icons/${size}x${size}/x2goclient.png"
	done
	insinto /usr/share/x2goclient/icons
	doins res/img/icons/x2goclient.xpm
	doins res/img/icons/128x128/{x2goclient,x2gosession}.png

	doman man/man1/x2goclient.1
	einstalldocs
}
