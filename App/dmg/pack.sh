#!/bin/sh
# pack.sh APP OUT: Skillface.app as a dmg that opens like an installer: a 600x400 window on
# background.png: the app on the left, its line of sight, and Applications on the right.
#
# Finder is the only thing that writes a window's layout (.DS_Store) without a dependency, so the
# image is made writable, mounted where Finder sees it, laid out by layout.applescript, then
# compressed. The first run asks to let the terminal control Finder.
set -eu
app=$1
out=$2
here=$(cd "$(dirname "$0")" && pwd)
name=Skillface
volume=/Volumes/$name

# Finder finds the disk by its name, so another one called Skillface (an older dmg) would be laid
# out instead.
if [ -e "$volume" ]; then
	echo "eject $volume first: Finder lays out the disk by name" >&2
	exit 1
fi

work=$(mktemp -d)
staging=Skillface-packing-$$
trap 'for v in "$volume" "/Volumes/$staging"; do hdiutil detach -quiet -force "$v" 2>/dev/null || true; done; rm -rf "$work"' EXIT

mkdir -p "$work/root/.background"
cp -R "$app" "$work/root/"
ln -s /Applications "$work/root/Applications"
# One file for both kinds of screen: Finder picks the 2x picture on Retina.
tiffutil -cathidpicheck "$here/background.png" "$here/background@2x.png" -out "$work/root/.background/background.tiff"

# Room for what Finder writes on top of the app.
size=$(($(du -sm "$work/root" | cut -f1) + 16))m
# macOS can refuse writes to /Volumes/Skillface/Skillface.app on a Mac that has opened an earlier
# Skillface dmg (App Management guards the path it remembers), so the app goes in under another
# name and the disk is renamed once nothing is left to write inside the app.
chmod -R go-w "$work/root"
hdiutil create -volname "$staging" -srcfolder "$work/root" -fs HFS+ -format UDRW -size "$size" -ov "$work/rw.dmg"
hdiutil attach -quiet -readwrite -noverify -noautoopen -mountpoint "/Volumes/$staging" "$work/rw.dmg"
diskutil quiet rename "/Volumes/$staging" "$name"
# Attached again so it mounts where its new name says, which is where Finder looks.
hdiutil detach -quiet "/Volumes/$staging" 2>/dev/null || hdiutil detach -quiet "$volume"
hdiutil attach -quiet -readwrite -noverify -noautoopen "$work/rw.dmg"
test -d "$volume"
osascript "$here/layout.applescript" "$name"
sync

# Finder can hold the disk for a moment after closing its window.
for try in 1 2 3 4 5; do
	hdiutil detach -quiet "$volume" && break
	sleep 2
done
test ! -e "$volume"

hdiutil convert -quiet "$work/rw.dmg" -format UDZO -imagekey zlib-level=9 -ov -o "$out"
