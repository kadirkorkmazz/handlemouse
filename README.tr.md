<div align="center">

<img src="assets/icon.png" width="128" alt="HandleMouse simgesi">

# HandleMouse

macOS için Logitech MX Master hareketleri, tuşları ve kaydırması. Universal Control ile geçtiğin Mac'te de çalışır.

[![Son sürüm](https://img.shields.io/github/v/release/kadirkorkmazz/handlemouse?label=s%C3%BCr%C3%BCm)](https://github.com/kadirkorkmazz/handlemouse/releases/latest)
[![Derleme](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml)
[![MIT lisansı](https://img.shields.io/badge/lisans-MIT-blue)](LICENSE)

[![macOS için indir](assets/download-tr.svg)](https://github.com/kadirkorkmazz/handlemouse/releases/latest/download/HandleMouse.zip)

macOS 13 ya da sonrası · Apple silicon ve Intel

[English](README.md) | [Deutsch](README.de.md) | [Español](README.es.md) | [Français](README.fr.md) | Türkçe

</div>

Logi Options+ ile kullanılan Logitech MX Master serisi fareler için küçük bir macOS menü çubuğu uygulaması. Farenin
tuşlarını ve tekerleklerini, Universal Control ile geçtiğin Mac dahil iki Mac'inde de istediğin gibi çalıştırır.

Universal Control ile tek fareyi iki Mac'te kullanabilirsin. Ama Logi Options+ ayarları yalnızca farenin bağlı olduğu
Mac'te geçerli olur. Diğerinde başparmak tuşu ve kaydırma ayarların istediğin gibi çalışmaz. HandleMouse bu ayarlar
için Logi Options+'ın yerine geçer: her Mac'te ayrı çalışır ve oraya gelen fare girdisini işler. Ayarları
HandleMouse'ta yaparsın, Logi Options+'tan okunmaz.

<img src="assets/settings-tr.png" width="400" alt="HandleMouse ayarlar penceresi">

## Özellikler

- **Başparmak tuşu:** Basılı tutup fareyi sola, sağa, yukarı ya da aşağı kaydır veya yalnızca tıkla. Her birine ayrı
  işlem atanabilir. Varsayılan ayarda masaüstleri arasında geçer, Mission Control'ü ve App Exposé'yi açar.
- **İleri, geri ve tekerlek tuşları:** Her birine bir işlem atanabilir.
- **İşlemler:** Masaüstü değiştirme, Mission Control, App Exposé, masaüstünü gösterme, Smart Zoom, geri ve ileri, orta
  tık, medya ve ses tuşları, ekran görüntüsü ya da kaydettiğin herhangi bir klavye kısayolu.
- **Tekerlek:** Yön, hız, yumuşak kaydırma, kademeli ya da serbest dönüş.
- **Yan tekerlek:** Yön ve hız.
- Türkçe, Almanca, Fransızca, İngilizce ve İspanyolca.

Trackpad'ine ve diğer farelerine dokunmaz.

## Gereksinimler

- macOS 13 ya da sonrası, Apple silicon ya da Intel
- Bluetooth ile bağlı, Logitech MX Master serisi bir fare. USB alıcılar desteklenmez.

## Kurulum

1. [Releases](https://github.com/kadirkorkmazz/handlemouse/releases) sayfasından `HandleMouse.zip` dosyasını indir,
   aç ve HandleMouse'u Uygulamalar klasörüne taşı.
2. HandleMouse'u aç. macOS, internetten indirilen uygulamayı açmak isteyip istemediğini sorar, **Aç**'a tıkla.
3. **Sistem Ayarları > Gizlilik ve Güvenlik > Erişilebilirlik** bölümünde HandleMouse'a izin ver. Kendiliğinden
   çalışmaya başlar.
4. Aşağıda anlatıldığı gibi Logi Options+'ı kapat.

HandleMouse'un Dock simgesi yoktur. **Ayarlar** ve **Oturum açılınca başlat** için menü çubuğundaki fare simgesine
tıkla.

### Logi Options+'ı kapatma

Logi Options+ çalışırken başparmak tuşunu kendine alır ve HandleMouse bu tuşu göremez. Penceresini kapatmak yetmez,
çünkü bir parçası arka planda çalışmaya devam eder. O parçayı durdurmak için Terminal'e şunu yaz:

```
launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr
```

Mac'i yeniden başlatınca geri gelir. Logi Options+'a başka bir şey için ihtiyacın yoksa uygulamayı kaldır.

LinearMouse gibi kaydırmayı değiştiren başka bir uygulama kullanıyorsan kaydırmayı yalnızca birinde değiştir.

## İzinler ve gizlilik

- **Erişilebilirlik** gereklidir. macOS bu izni, HandleMouse fare ve klavye girdisini aldığı, değiştirdiği ve işlem
  yaptığı için ister. Klavye kısmı, başparmak tuşu kendini ⌘Tab olarak bildirdiği için gerekir.
- **Giriş İzleme** yalnızca kademeli ya da serbest dönüşü seçmek için gerekebilir, çünkü bu ayar farenin içinde
  saklanır. Gerekirse ayarlar penceresi bunu söyler.

Girdi Mac'inde işlenir. HandleMouse yazdıklarını ya da yaptıklarını kaydetmez ve internete bağlanan bir kod içermez.
Ayarlarını saklar, macOS sistem günlüğüne de hangi işlemin çalıştığı ya da farenin bağlandığı gibi kısa notlar yazar.

## Güncelleme

HandleMouse'tan çık, Uygulamalar klasöründeki uygulamayı yenisiyle değiştir ve aç.

## Kaldırma

1. HandleMouse menüsünde **Oturum açılınca başlat**'ı kapat, sonra uygulamadan çık.
2. Uygulamayı Uygulamalar klasöründen Çöp Sepeti'ne taşı.
3. Erişilebilirlik listesinden, varsa Giriş İzleme listesinden de kaldır.
4. Ayarlarını da silmek için Terminal'e `defaults delete io.github.kadirkorkmazz.handlemouse` yaz.

## Sınırlamalar

HandleMouse, Logi Options+'ın işaretçi hızı (DPI), pil düzeyi ve donanım yazılımı güncellemeleri gibi diğer
özelliklerinin yerini tutmaz.

## Kaynaktan derleme

Xcode gerekir. 27.2 sürümü kullanıldı, diğerleri denenmedi.

```
swift test
./build.sh
```

`swift test` XCTest'i bulamazsa komutun başına `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` ekle.

`build.sh`, `dist/HandleMouse.app` ve `dist/HandleMouse.zip` dosyalarını oluşturur. Hiçbir şey kurmaz.
Developer ID sertifikan yoksa derlemen ad hoc imzalanır ve macOS her derlemeden sonra Erişilebilirlik iznini yeniden
ister.

## Lisans

[MIT](LICENSE). Bazı bölümler, yine MIT lisanslı [LinearMouse](THIRD_PARTY_NOTICES.md)'tan uyarlandı.

Bu projenin Logitech ya da Apple ile bağlantısı yoktur.
