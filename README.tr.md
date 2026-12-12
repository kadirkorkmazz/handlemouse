# HandleMouse

[English](README.md)

Logi Options+ ile kullanılan Logitech MX Master serisi fareler için küçük bir macOS menü çubuğu uygulaması. Universal
Control ile iki Mac'te tek fare kullanırken Logi Options+ ayarları yalnızca farenin bağlı olduğu Mac'te geçerli olur,
diğerinde çalışmaz. HandleMouse bu ayarlar için Logi Options+'ın yerine geçer: iki Mac'te ayrı ayrı çalışır ve
tuşlarla tekerleklerin ikisinde de ayarladığın gibi çalışmasını sağlar. Ayarlar HandleMouse'ta yapılır, Logi
Options+'tan okunmaz.

Başparmak tuşuna basılı tutup kaydırma, ileri, geri ve tekerlek tuşlarına işlem atama, kaydırma yönü ve hızı, yumuşak
kaydırma ve tekerleğin kademeli ya da serbest dönmesi ayarlanabilir. Uygulama Türkçe ve İngilizcedir.

**Gereken:** macOS 13 ya da sonrası, Bluetooth ile bağlı, Logitech MX Master serisi bir fare. USB alıcı desteklenmez.

HandleMouse, MX Master 3 ile geliştirildi. Kademeli ya da serbest dönme yalnızca MX Master 3'te, farenin bağlı olduğu
Mac'ten seçilebilir.

## Kurulum

İki Mac kullanıyorsan ikisinde de yap.

1. [Releases](https://github.com/kadirkorkmazz/handlemouse/releases) sayfasından `HandleMouse.zip` dosyasını indir,
   aç ve HandleMouse'u Uygulamalar klasörüne taşı.
2. Uygulamayı aç. Apple tarafından onaylanmadığı (notarize edilmediği) için macOS engeller. Uyarıyı kapat.
3. **Sistem Ayarları > Gizlilik ve Güvenlik** bölümünde aşağı in, **Yine de Aç**'a tıkla ve onayla. Düğme, uygulamayı
   açmayı denedikten sonra yaklaşık bir saat görünür. Bunu yalnızca uygulamanın kaynağına güveniyorsan yap.
4. **Gizlilik ve Güvenlik > Erişilebilirlik** bölümünde HandleMouse'a izin ver.
5. Logi Options+ başparmak tuşunu kendine aldığı için onu kaldır ya da Terminal'de durdur (Mac yeniden başlayınca
   geri gelir): `launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr`

Güncellemede ayarların ve Erişilebilirlik iznin korunur. Tuşlar çalışmazsa HandleMouse'u Erişilebilirlik listesinden
**−** ile silip izni yeniden ver.

## Bilmen gerekenler

- Girdi Mac'inde işlenir. Uygulama yazdıklarını kaydetmez ve internete bağlanan bir kod içermez.
- Logitech ya da Apple ile bağlantısı yoktur.

İzinler, kaldırma ve kaynaktan derleme için [İngilizce README](README.md)'ye bak. Lisans: [MIT](LICENSE).
