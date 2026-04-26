#!/bin/bash

# Required by functions as mentioned on header info
set -o pipefail

# Load 'rc' helpers
GENFUN_MODULES="rc portage"

# Load Gentoo helpers
. /lib/gentoo/functions.sh

srcdir=$(dirname $(realpath $0))

einfo "Switching to root environment: ${srcdir}"
cd ${srcdir}

export UWSGICONFIG_PHPLIBDIR=/usr/lib64/php8.3/lib64
export UWSGICONFIG_PHPDIR=/usr/lib64/php8.3

eindent
einfo "Environment PHP root path: ${UWSGICONFIG_PHPDIR}"
einfo "Environment PHP libdir path: ${UWSGICONFIG_PHPLIBDIR}"
eoutdent

if grep -q '"%s/lib"' plugins/php/uwsgiplugin.py; then
	einfo "Patching php script: uwsgiplugin.py"
	sed -i 's#"%s/lib"#"%s/lib64"#' plugins/php/uwsgiplugin.py
fi

if grep -q 'plugin_dir = \.' buildconf/base.ini; then
	einfo "Patching build profile: base"
	sed -i "s#plugin_dir = \\.#plugin_dir = ${srcdir}#" buildconf/base.ini
fi

einfo "Cleaning build environment"
python uwsgiconfig.py -c || die "Could not clean environment"

einfo "Building uwsgi base executable"
python uwsgiconfig.py -b nolang > /dev/null 2>&1 || die "Could not build base binary"

einfo "Building php plugin"
python uwsgiconfig.py -p plugins/php > /dev/null || die "Could not build php plugin"

hr
einfo "Build complete, update manually user running PATH variable to:"
eindent
einfo 'export PATH=${PATH}:~/.runtime/uwsgi-2.0.31'
eoutdent
