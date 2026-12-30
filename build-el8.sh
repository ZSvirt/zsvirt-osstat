#!/bin/bash

set -euo pipefail

readonly PACKAGE_NAME="zsvirt-osstat"
readonly PACKAGE_VERSION="1.0.0"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly TOP_DIR="${RPMBUILD_TOPDIR:-${SCRIPT_DIR}/rpmbuild}"
readonly SOURCE_ROOT="$(mktemp -d)"

cleanup()
{
    rm -rf -- "${SOURCE_ROOT}"
}
trap cleanup EXIT

if ! command -v rpmbuild >/dev/null 2>&1; then
    echo "rpmbuild is required; install it with: dnf install -y rpm-build" >&2
    exit 1
fi

mkdir -p \
    "${TOP_DIR}/BUILD" \
    "${TOP_DIR}/BUILDROOT" \
    "${TOP_DIR}/RPMS" \
    "${TOP_DIR}/SOURCES" \
    "${TOP_DIR}/SPECS" \
    "${TOP_DIR}/SRPMS" \
    "${SOURCE_ROOT}/${PACKAGE_NAME}-${PACKAGE_VERSION}"

cp -a \
    "${SCRIPT_DIR}/LICENSE" \
    "${SCRIPT_DIR}/README.md" \
    "${SCRIPT_DIR}/README.zh.md" \
    "${SCRIPT_DIR}/zsvirt-osstat.service" \
    "${SCRIPT_DIR}/conf" \
    "${SCRIPT_DIR}/src" \
    "${SOURCE_ROOT}/${PACKAGE_NAME}-${PACKAGE_VERSION}/"

tar -C "${SOURCE_ROOT}" -czf \
    "${TOP_DIR}/SOURCES/${PACKAGE_NAME}-${PACKAGE_VERSION}.tar.gz" \
    "${PACKAGE_NAME}-${PACKAGE_VERSION}"
cp -a "${SCRIPT_DIR}/${PACKAGE_NAME}.spec" "${TOP_DIR}/SPECS/"

rpmbuild -ba \
    --define "_topdir ${TOP_DIR}" \
    "${TOP_DIR}/SPECS/${PACKAGE_NAME}.spec"

echo "Binary RPM: ${TOP_DIR}/RPMS/noarch/${PACKAGE_NAME}-${PACKAGE_VERSION}-2.el8.noarch.rpm"
echo "Source RPM: ${TOP_DIR}/SRPMS/${PACKAGE_NAME}-${PACKAGE_VERSION}-2.el8.src.rpm"
