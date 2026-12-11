# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop git-r3 qmake-utils

DESCRIPTION="Graphical MQTT client for subscribing and publishing to a broker"
HOMEPAGE="https://github.com/emqx/qmqtt-client"
EGIT_REPO_URI="https://github.com/emqx/qmqtt-client.git"
EGIT_COMMIT="5f208d933efd724cd9561b25d6bfbb32d42cd4ee"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64 ~x86"

RDEPEND="
	>=app-misc/qmqtt-1.0.8:=
	dev-qt/qtbase:6[gui,network,widgets]
"
DEPEND="${RDEPEND}"
BDEPEND="dev-qt/qtbase:6[widgets]"

src_configure() {
	eqmake6
}

src_install() {
	dobin qmqtt-client
	domenu qmqtt-client.desktop
}
