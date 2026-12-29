#!/bin/bash
# Runs in an amd64 container, and cross-compiles the arm64 packages. The amd64 job
# builds the arch-independent ones, and runs the tests.
set -eux

export DEBIAN_FRONTEND=noninteractive
export DEB_BUILD_OPTIONS="nocheck parallel=${KX_BUILD_JOBS:-8}"

dpkg --add-architecture arm64
# The repo's amd64 and arm64 libc6 have different changelogs, and dpkg won't
# install both unless it skips them.
echo 'path-exclude=/usr/share/doc/*' >/etc/dpkg/dpkg.cfg.d/no-docs

mkdir -p /tmp/build.tmp
cp -a . /tmp/build.tmp/code
cd /tmp/build.tmp/code

apt-get update -q
apt-get install -qy --no-install-recommends crossbuild-essential-arm64
apt-get build-dep -qy --no-install-recommends --host-architecture arm64 ./

dpkg-buildpackage --host-arch arm64 --build=any -uc -us

cp ../*.deb /kx/source/build-trixie/
