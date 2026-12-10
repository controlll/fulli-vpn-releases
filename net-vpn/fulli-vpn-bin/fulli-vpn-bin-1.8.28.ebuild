# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg

DESCRIPTION="Fulli VPN desktop client with a system-wide tunnel"
HOMEPAGE="https://fulli.net"
RELEASE_URI="https://github.com/controlll/fulli-vpn-releases/releases/download/gentoo-v${PV}"
SRC_URI="
	amd64? ( ${RELEASE_URI}/Fulli-VPN-${PV}-gentoo-amd64.tar.xz )
	arm64? ( ${RELEASE_URI}/Fulli-VPN-${PV}-gentoo-arm64.tar.xz )
"
S="${WORKDIR}"

LICENSE="all-rights-reserved GPL-3 MIT Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="mirror strip"
QA_PREBUILT="usr/bin/fulli-vpn usr/lib/fulli-vpn/*"

RDEPEND="
	amd64? ( >=sys-libs/glibc-2.39 )
	arm64? ( >=sys-libs/glibc-2.36 )
	app-misc/ca-certificates
	dev-libs/glib:2
	dev-libs/libayatana-appindicator
	gnome-base/librsvg:2
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	|| ( sys-auth/polkit[elogind] sys-auth/polkit[systemd] )
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-misc/xdg-utils
"

src_install() {
	dobin usr/bin/fulli-vpn
	exeinto /usr/lib/fulli-vpn
	doexe usr/lib/fulli-vpn/{fulli-auth,fulli-linux,fulli-tun,sing-box}
	insinto /usr/share
	doins -r usr/share/{applications,fulli-vpn,icons,polkit-1}
	dodoc usr/share/doc/fulli-vpn/*
	keepdir /var/lib/fulli-vpn/tun-access
}

pkg_prerm() {
	# Keep previously approved users on upgrade, revoke the grants on removal.
	[[ -n ${REPLACED_BY_VERSION} ]] && return
	local grant
	for grant in "${EROOT}"/var/lib/fulli-vpn/tun-access/allow-*; do
		[[ -f ${grant} && ${grant##*/} =~ ^allow-[0-9]+$ ]] || continue
		rm -f -- "${grant}" || die
	done
}
