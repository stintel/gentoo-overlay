# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="MQTT client library for Qt"
HOMEPAGE="https://github.com/emqx/qmqtt"
SRC_URI="https://github.com/emqx/qmqtt/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="|| ( BSD EPL-1.0 )"
SLOT="0/1"
KEYWORDS="~amd64 ~x86"

RDEPEND="dev-qt/qtbase:6[network,ssl]"
DEPEND="${RDEPEND}"
BDEPEND="dev-qt/qtbase:6"
