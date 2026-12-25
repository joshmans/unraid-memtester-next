#!/bin/bash
# ./build.sh [version]   builds packages/memtester-next-<version>.txz and stamps
# memtester-next.plg with the version, SHA-256 and CHANGELOG.md
set -e
NAME=memtester-next
VERSION="${1:-$(date +%Y.%m.%d)}"
cd "$(dirname "$0")"

sha() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
[ "$(sha vendor/memtester)" = "$(cat vendor/memtester.sha256)" ] || { echo "vendor/memtester does not match vendor/memtester.sha256" >&2; exit 1; }

PLUG="usr/local/emhttp/plugins/$NAME"
rm -rf package-temp
mkdir -p package-temp packages
rm -f packages/$NAME-*.txz
cp -R source/usr package-temp/
mkdir -p "package-temp/$PLUG/bin" "package-temp/$PLUG/LICENSES/patches"
cp vendor/memtester "package-temp/$PLUG/bin/"
cp vendor/memtester.COPYING "package-temp/$PLUG/LICENSES/memtester.txt"
cp vendor/patches/*.patch "package-temp/$PLUG/LICENSES/patches/"
cp LICENSE "package-temp/$PLUG/LICENSES/memtester-next.txt"
echo "$VERSION" > "package-temp/$PLUG/VERSION"
find package-temp -type d -exec chmod 755 {} \;
find package-temp -type f -exec chmod 644 {} \;
chmod 755 "package-temp/$PLUG/bin/memtester" "package-temp/$PLUG/scripts/"{runner,start,stop,kill,clear,none}

# only the plugin's own folder goes in: entries for usr/ and friends would change the owner of system folders
COPYFILE_DISABLE=1 tar -C package-temp --owner=0 --group=0 --numeric-owner -cJf "packages/$NAME-$VERSION.txz" "$PLUG" 2>/dev/null \
  || COPYFILE_DISABLE=1 tar -C package-temp --uid 0 --gid 0 -cJf "packages/$NAME-$VERSION.txz" "$PLUG"
if tar -tJf "packages/$NAME-$VERSION.txz" | grep -v "^$PLUG/" ; then echo "package has entries outside $PLUG/" >&2; exit 1; fi
rm -rf package-temp
SHA256=$(sha "packages/$NAME-$VERSION.txz")

python3 - "$VERSION" "$SHA256" <<'PY'
import re, sys
version, sha256 = sys.argv[1:3]
s = open('memtester-next.plg').read()
log = open('CHANGELOG.md').read().replace(']]>', ']]]]><![CDATA[>')
s = re.sub(r'<!ENTITY version "[^"]*">', f'<!ENTITY version "{version}">', s)
s = re.sub(r'<!ENTITY sha256 "[^"]*">', f'<!ENTITY sha256 "{sha256}">', s)
s = re.sub(r'(<CHANGES><!\[CDATA\[\n).*?(\n\]\]></CHANGES>)', lambda m: m.group(1) + log.strip() + m.group(2), s, flags=re.S)
open('memtester-next.plg', 'w').write(s)
PY
python3 -c "import xml.etree.ElementTree as E; E.parse('memtester-next.plg')"
echo "built packages/$NAME-$VERSION.txz (sha256 $SHA256)"
