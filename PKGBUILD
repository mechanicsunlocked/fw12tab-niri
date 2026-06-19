# Maintainer: Sven Mathieu <mechanicsunlocked@drotiesel.lu>
pkgname=fw12tab-niri-git
_pkgname=fw12tab-niri
pkgver=r0.0000000
pkgrel=1
pkgdesc="KDE-style tablet mode for the Framework Laptop 12 on niri: auto-rotation + an input-method on-screen keyboard that auto-shows on text focus"
arch=('x86_64')
url="https://github.com/mechanicsunlocked/fw12tab-niri"
license=('MIT')
depends=('bash' 'iio-sensor-proxy' 'jq' 'squeekboard' 'libnotify' 'niri')
optdepends=('niri: required for intended use')
makedepends=('git' 'gcc')
provides=("$_pkgname")
conflicts=("$_pkgname")
source=("git+$url.git")
sha256sums=('SKIP')

pkgver() {
  cd "$_pkgname"
  printf "r%s.%s" "$(git rev-list --count HEAD)" "$(git rev-parse --short HEAD)"
}

build() {
  cd "$_pkgname"
  # SW_TABLET_MODE switch reader (C, kernel uapi headers only).
  cc -O2 -o "$srcdir/tabletmode" lib/tabletmode.c
}

package() {
  cd "$_pkgname"
  install -Dm755 bin/fw12tab-niri          "$pkgdir/usr/bin/fw12tab-niri"
  install -Dm755 "$srcdir/tabletmode"      "$pkgdir/usr/lib/$_pkgname/tabletmode"
  install -Dm755 system/fw12tab-niri-bind-tablet-switch "$pkgdir/usr/lib/$_pkgname/bind-tablet-switch"
  install -Dm644 system/fw12tab-niri-tablet-switch.service "$pkgdir/usr/lib/systemd/system/fw12tab-niri-tablet-switch.service"
  install -Dm755 system/fw12tab-niri-tablet-switch-sleep "$pkgdir/usr/lib/systemd/system-sleep/fw12tab-niri-tablet-switch"
  install -Dm644 system/fw12tab-niri-tablet.conf "$pkgdir/usr/share/$_pkgname/mkinitcpio-fw12tab-niri-tablet.conf"
  install -Dm644 niri/fw12tab-niri.kdl     "$pkgdir/usr/share/$_pkgname/fw12tab-niri.kdl"
  install -Dm644 README.md                 "$pkgdir/usr/share/doc/$_pkgname/README.md"
  install -Dm644 LICENSE                    "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
