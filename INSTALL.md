# Kurulum

Sürüm: UDFarama 2.0.1

Paketleri [GitHub Releases](https://github.com/adalettekno/UDFarama/releases/tag/2.0.1) sayfasından indirin.

## Debian / Ubuntu / PikaOS

İndirdiğiniz `.deb` dosyasının bulunduğu dizinde:

```sh
sudo apt install ./UDFarama_2.0.1_amd64.deb
```

amd64 paketi 64 bit Intel/AMD içindir; ARM makinede kurulmaz. CI çıktısının adı `UDFarama.deb` olabilir.

## Arch Linux / CachyOS

İndirdiğiniz `.pkg.tar.zst` dosyasının bulunduğu dizinde:

```sh
sudo pacman -Syu
sudo pacman -U ./udfarama-2.0.1-1-any.pkg.tar.zst
udfarama
```

Bağımlılıklar pacman tarafından kurulur: `python>=3.10`, `python-gobject`, `gtk4`, `libadwaita`, `sqlite`, `xz`, `hicolor-icon-theme`. Python'un SQLite ve LZMA modülleri için Arch'ta isteğe bağlı olan `sqlite` ve `xz` burada zorunludur. `pip`, AUR yardımcısı veya `.deb` dönüştürücü gerekmez.

`any`, uygulamanın yalnızca Python kaynakları/veri içerdiğini belirtir. CI, resmi Arch Linux x86_64 ortamında çalışır; diğer mimariler ve gerçek CachyOS/KDE oturumu ayrıca denenmelidir. Bu paket AUR'a veya resmi depolara yüklenmiş değildir; sonraki sürümleri Releases üzerinden indirip `pacman -U` ile güncelleyin.

Her iki pakette de komut/paket adı `udfarama`, uygulama kimliği `com.adalettekno.UDFarama` olur. Uygulama KDE Plasma ve diğer masaüstlerinin uygulama menüsünde simgesiyle görünür; masaüstüne dosya bırakılmaz. Uygulamayı normal kullanıcı olarak çalıştırın.

# Kaldırma ve kullanıcı verileri

Önce uygulama ayarlarından oturum açılışında başlatmayı kapatın, ardından uygulamayı kapatın.

Debian / Ubuntu / PikaOS:

```sh
sudo apt remove udfarama
```

Arch Linux / CachyOS:

```sh
sudo pacman -Rns udfarama
```

Paket kaldırma kullanıcı verilerini silmez. Varsayılan konumlar:

- Ayarlar: `~/.config/com.adalettekno.UDFarama/`
- SQLite indeksleri: `~/.local/share/com.adalettekno.UDFarama/indexes/`
- Günlükler: `~/.local/state/com.adalettekno.UDFarama/`
- Kullanıcı otomatik başlatma girdisi: `~/.config/autostart/com.adalettekno.UDFarama.desktop`

XDG dizin değişkenleri veya `UDFARAMA_CONFIG_DIR`, `UDFARAMA_DATA_DIR`, `UDFARAMA_AUTOSTART_DIR` ayarlandıysa ilgili konumlar kullanılır. Tam temizleme isterseniz yukarıdaki uygulamaya ait verileri elle silebilirsiniz; indeksleri silmek sonraki kullanımda yeniden indekslemeyi gerektirir. Belgeleriniz paket tarafından değiştirilmez.

# Paket oluşturma

## Debian

`dpkg-deb` kurulu olsun. Depo kökünde:

```sh
python3 tools/build_deb.py
```

Paket `dist/amd64/UDFarama.deb` olarak yazılır. Mimari farklıysa klasörün adı değişir. Mevcut Debian paketleme süreci korunur.

## Arch / CachyOS: güncel kaynak ağacı

```sh
sudo pacman -Syu --needed base-devel python
python tools/build_arch.py
```

Komutu normal kullanıcı olarak depo kökünde çalıştırın. `makepkg`, gerektiğinde bağımlılık kurulumu için sudo kullanır. Paket `dist/arch/udfarama-2.0.1-1-any.pkg.tar.zst` olur. Komut paketi kurmaz; testleri sanal ekran ve D-Bus oturumunda çalıştırır. Yerel kaynak değişiklikleri pakete dahil edilir. `--prepare-only` yalnızca kaynak arşivini ve SHA-256 doğrulamalı PKGBUILD dosyasını hazırlar.

## Arch / CachyOS: sabit 2.0.1 yayını

```sh
cd packaging/arch
makepkg -s
sudo pacman -U ./udfarama-2.0.1-1-any.pkg.tar.zst
```

Bu PKGBUILD, GitHub'daki 2.0.1 etiketinin kaynak arşivini indirir ve kayıtlı SHA-256 değerini doğrular. Yeni bir sürüm için `pkgver`, `pkgrel` ve arşivin `sha256sums` değeri güncellenmelidir. Aynı uygulama sürümünün paketleme düzeltmelerinde `pkgrel` artırılır.

## CI ve yayın

Her PR ve main güncellemesinde Debian testleri/paketi ile Arch testleri/paketi ayrı işlerde hazırlanır. Arch işi `archlinux:base` konteynerinde normal kullanıcıyla `makepkg` çalıştırır; üretilen paketi kurar, kurulu uygulamanın penceresini sanal ekranda açar ve kaldırmayı doğrular. Yerelde Podman veya Docker ile aynı kontrol yapılabilir:

```sh
podman run --rm -v "$PWD:/work" -w /work docker.io/library/archlinux:base bash tools/test_arch.sh
```

Her iki iş başarılı olunca main üzerindeki yayın işi sürüm numarasıyla GitHub Release oluşturur veya mevcut yayına eksik paketi ekler. Yayımlanmış dosyalar üzerine yazılmaz. Mevcut sürüme eklenen paketin uygulama kaynakları sürüm etiketiyle aynı olmak zorundadır; uygulama değişiklikleri yeni sürüm gerektirir. Elle başlatılan CI paket üretip artifact olarak saklar, yayın yapmaz.

# Geliştirme kısayolu

Paket kurmadan menü girişi için (depo kökünde):

```sh
python3 tools/install_desktop.py
```

Bu, kaynak ağacını `PYTHONPATH` ile açan bir kullanıcı menü kısayolu yazar. Paketli kuruluma geçerken kullanıcı kısayolu sistem menü girdisini gölgeleyebilir; `~/.local/share/applications/com.adalettekno.UDFarama.desktop` dosyasını kaldırın (özel `XDG_DATA_HOME` varsa onu kullanın).
