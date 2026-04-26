#!/bin/bash

# Required by functions as mentioned on header info
set -o pipefail

# Load 'rc' helpers
GENFUN_MODULES="rc portage"

# Load Gentoo helpers
. /lib/gentoo/functions.sh

targetuser=$1
targetruntime="/home/${targetuser}/.runtime"
uwsgiroot=$(dirname $(realpath $0))
uwsgiversion="2.0.31"

uwsgi_php_dump_environment() {
    einfo "Building environment:"
    eindent
    einfo "Target user name: ${targetuser}"
    einfo "Target runtime path: ${targetruntime}"
    einfo "Source uWSGI path: ${uwsgiroot}"
    eoutdent
}

uwsgi_php_check_environment() {
    if [ "$targetuser" == "" ]; then
        eerror "Missing target username"
        exit 1
    fi

    if [ ! -d "${targetruntime}" ]; then
        eerror "Runtime environment doesn't exists: ${targetruntime}"
        exit 1
    fi
}

uwsgi_php_check_requirements() {
    if [ ! -f uwsgi-${uwsgiversion}.tar.gz ]; then
        einfo "Downloading sources: uwsgi-${uwsgiversion}"
        wget -q https://github.com/unbit/uwsgi/archive/refs/tags/${uwsgiversion}.tar.gz -O uwsgi-${uwsgiversion}.tar.gz
    fi
}

uwsgi_php_install_sources() {
    einfo "Extracting uwsgi sources"
    cd /home/${targetuser}/.runtime
    tar -xf "${uwsgiroot}/uwsgi-${uwsgiversion}.tar.gz"

    einfo "Installing build script and fix permissions"
    cp ${uwsgiroot}/build.sh ./uwsgi-${uwsgiversion}/
    chown -R ${targetuser}:${targetuser} uwsgi-${uwsgiversion}

    einfo "Executing build script as user: ${targetuser}"
    hr
    su -c "bash /home/${targetuser}/.runtime/uwsgi-${uwsgiversion}/build.sh" ${targetuser}
}

uwsgi_php_check_environment
uwsgi_php_dump_environment

uwsgi_php_check_requirements
uwsgi_php_install_sources
