#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	desktop-file-utils \
	gettext              \
	git                  \
	gtk4                 \
	hicolor-icon-theme   \
	libadwaita           \
	meson                \
	ninja                \
	nmap                 \
	python               \
	python-gobject

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Installing python-nmap..."
echo "---------------------------------------------------------------"
python_nmap_version=0.7.1
curl -fL --retry 30 --retry-connrefused --retry-delay 1 \
	"https://files.pythonhosted.org/packages/f7/1b/8e6b3d1461331e4e8600faf099e7c62ba3c1603987dafdd558681fb8ba37/python-nmap-$python_nmap_version.tar.gz" \
	-o /tmp/python-nmap.tar.gz
tar -xzf /tmp/python-nmap.tar.gz -C /tmp
site_packages=$(python -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')
cp -r "/tmp/python-nmap-$python_nmap_version/nmap" "$site_packages/"
rm -rf "$site_packages/nmap/test_nmap.py" "$site_packages/nmap/__pycache__"

echo "Building NetPeek from source..."
echo "---------------------------------------------------------------"
git clone https://github.com/ZingyTomato/NetPeek ./NetPeek && (
	cd ./NetPeek

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -vi 'rc\|alpha\|beta' | head -1)
	git checkout "$TAG"
	echo "${TAG#v}" > ~/version

	meson setup build --prefix=/usr --buildtype=release
	meson compile -C build
	meson install -C build
)
