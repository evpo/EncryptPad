#!/usr/bin/env bash
set -euo pipefail

version=$1
output=$2
output=$(realpath -m "$output")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

package="$work/package"
install -d "$package/DEBIAN" "$package/usr/bin" "$package/usr/share/doc/encryptpad" "$work/debian"
install -m 755 bin/release/{encryptpad,encryptcli} "$package/usr/bin/"
cp -a linux_deployment/de_install/usr/share/. "$package/usr/share/"
install -m 644 license.txt "$package/usr/share/doc/encryptpad/copyright"
install -m 644 license_3rd_party.txt "$package/usr/share/doc/encryptpad/"

# dpkg-shlibdeps reads source package metadata from the working directory.
cat > "$work/debian/control" <<'EOF'
Source: encryptpad
Section: utils
Priority: optional
Maintainer: EncryptPad contributors <encryptpad@users.noreply.github.com>

Package: encryptpad
Architecture: any
Description: Text editor and command-line tool for encrypted files
EOF
dependencies=$(cd "$work" && dpkg-shlibdeps -O package/usr/bin/encryptpad package/usr/bin/encryptcli)
cat > "$package/DEBIAN/control" <<EOF
Package: encryptpad
Version: $version
Architecture: $(dpkg --print-architecture)
Maintainer: EncryptPad contributors <encryptpad@users.noreply.github.com>
Section: utils
Priority: optional
Depends: ${dependencies#shlibs:Depends=}, libqt6svg6, qt6-qpa-plugins
Homepage: https://github.com/${GITHUB_REPOSITORY:-evpo/EncryptPad}
Description: Text editor and command-line tool for encrypted files
 EncryptPad opens, edits, and creates encrypted text and binary files.
EOF

mkdir -p "$(dirname "$output")"
dpkg-deb --root-owner-group --build "$package" "$output"
dpkg-deb --info "$output"
