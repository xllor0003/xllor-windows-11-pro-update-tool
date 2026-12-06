================================================================
  XLLOR - WINDOWS 11 PRO YUKSELTME TOOL  (v1.0)
  Wand / WeMod Electron Patcher
================================================================

  Tek dosya. Yonetici gerekmez. Turkce arayuz.

----------------------------------------------------------------
  NEDIR?
----------------------------------------------------------------

  Wand (eski adi WeMod) uygulamasinin yerel dosyalarini yamalar.
  Arayuzde "Pro" uyeligi aktif gibi gorunur.

  Uc islem yapar:

    1) UNPACK   ->  resources\app.asar arsivini resources\app\
                    klasorune acar.

    2) PATCH    ->  subscription:{...} JS blogunu Pro objesiyle
                    degistirir. remoteChannel:"stable" imzasini
                    tasiyan .js dosyalarinda eslesme arar.

    3) FUSE     ->  Wand.exe icindeki Electron fuse-wire baytlarini
                    "00" yapar (asar butunluk kontrolu kapali).

  Orijinal app.asar ".orig" olarak yedeklenir.
  Tek menu secimiyle geri donulur.

----------------------------------------------------------------
  GEREKSINIMLER
----------------------------------------------------------------

  - Windows 10 veya 11 (64-bit)
  - PowerShell 5.1+   (Windows'ta hazir gelir)
  - Wand veya WeMod kurulu olmali:
        %LOCALAPPDATA%\Wand
        %LOCALAPPDATA%\WeMod

----------------------------------------------------------------
  KURULUM
----------------------------------------------------------------

  1) Xllor.bat dosyasini indir.
  2) Bir klasore cikar (Masaustu yeterli).
  3) Cift tikla. UAC istemez, dogrudan acilir.

  "Engellendi" uyarisi gelirse:
     Sag tik -> Ozellikler -> Engellemeyi kaldir -> Uygula

----------------------------------------------------------------
  KULLANIM
----------------------------------------------------------------

  Tool acildiginda menu cikar:

     [1]  Patch uygula   (Pro yukseltme)
     [2]  Durum kontrolu
     [3]  Geri yukle     (restore / .orig)
     [4]  Cikis

  ----------------------------------------------------------
  [1] PATCH UYGULA
  ----------------------------------------------------------

     - Wand/WeMod acik ise otomatik kapatilir.
     - app.asar unpack edilir.
     - Eslesen .js dosyalari yamalanir.
     - Wand.exe fuse-wire yamalanir.
     - Uygulama otomatik baslatilir.

     Basarili cikti ornegi:

        [+] Yamalanan dosya: 2
        [+] Yedek olusturuldu: app.asar.orig
        [+] Fuse wire yamalandi
        [+] TAMAM - Pro yukseltme uygulandi

  ----------------------------------------------------------
  [2] DURUM KONTROLU
  ----------------------------------------------------------

     asar / orig / app klasorlerinin var olup olmadigini
     ve mevcut durumun PATCHLI mi TEMIZ mi oldugunu gosterir.
     Hicbir seyi degistirmez.

  ----------------------------------------------------------
  [3] GERI YUKLE
  ----------------------------------------------------------

     app.asar.orig varsa orijinal dosyayi geri koyar,
     app klasorunu siler. Sorun cikarsa buradan don.

  ----------------------------------------------------------
  [4] CIKIS
  ----------------------------------------------------------

     Hicbir seye dokunmaz.

----------------------------------------------------------------
  NASIL CALISIR  (KISA TEKNIK)
----------------------------------------------------------------

  ASAR yapisi:

     [8 byte]   magic + version
     [4 byte]   header size
     [N byte]   JSON dosya agaci (offset, size, unpacked)
     [ ... ]    dosya verisi

  Header'daki JSON agaci gezilir, her dosya offset+size ile
  cikarilir. unpacked:true olanlar app.asar.unpacked\
  klasorunden kopyalanir.

  Subscription override:

     Minified JS icinde su imza aranir:

        [i]:function(e,t){return e.account&&JSON.stringify(t)
          ===JSON.stringify(e.account)?e:{...e,account:t}}

     Eslesirse Pro objesi enjekte edilir:

        subscription:{
          status:"active", state:"active", plan:"pro",
          period:"yearly", trialing:false, gift:false,
          startedAt:"2024-01-01T00:00:00.000Z",
          endsAt:"2035-01-01T00:00:00.000Z",
          nextInvoice:{date:"2035-01-01T00:00:00.000Z",
                       currency:"USD"},
          pastDueInvoice:null, remoteChannel:"stable"
        }

     remoteChannel:"stable" alani hem imza hem sonradan
     tanima isareti olarak kullanilir.

  Fuse wire patch:

     Wand.exe icinde su sentinel string aranir:

        dL7pKGdnNz796PbbjQWNKmHXBZaB9tsX

     Bulundugu offset + 38'e iki bayt 0x30 0x30 ("00")
     yazilir. Bu, asar butunluk dogrulamasini kapatir.
     Zaten "00" ise atlanir.

----------------------------------------------------------------
  SSS  (SIKCA SORULAN SORULAR)
----------------------------------------------------------------

  S: Antivirus / Windows Defender uyari veriyor.
  C: .bat icinde inline PowerShell calistirmasi sezgisel
     tespit yapar. Dosyayi istisnaya ekle ya da kaynak kodu
     inceleyip kendin derle. Kapali kaynak degil.

  S: "app.asar missing" hatasi.
  C: Wand/WeMod kurulu degil ya da %LOCALAPPDATA% altinda
     farkli klasor adi kullaniyor. Kurulumu kontrol et.

  S: "unsupported build, nothing changed" hatasi.
  C: Wand surumu JS imzasini degistirmis. Tool yeni surume
     gore guncellenmeli. [3] ile geri yukle, issue ac.

  S: Patch sonrasi uygulama acilmiyor.
  C: [3] ile geri yukle. Fuse-wire offset'i kacmis olabilir.
     Surum numarasiyla issue ac.

  S: Guncelleme gelince Pro gidiyor.
  C: Normal. Her Wand guncellemesi app.asar'i yeniden yazar.
     [1]'i tekrar calistir.

  S: Yonetici gerekiyor mu?
  C: Hayir. Tum hedefler kullanici dizininde
     (%LOCALAPPDATA%), UAC istemez.

----------------------------------------------------------------
  DOSYA YAPISI
----------------------------------------------------------------

     xllor\
       Xllor.bat        <- ana tool (tek dosya)
       README.txt       <- bu dosya
       LICENSE
       docs\
         screenshot.png

----------------------------------------------------------------
  YOL HARITASI
----------------------------------------------------------------

  [ ]  GUI (WinForms wrapper) - menusuz tek tik
  [ ]  Otomatik surum algilama + imza guncelleme
  [ ]  Coklu dil (EN/TR)
  [ ]  Wand disi Electron uygulamalari icin genel mod

----------------------------------------------------------------
  YASAL UYARI
----------------------------------------------------------------

  Bu arac yalnizca egitim ve kendi sisteminde test amacli
  paylasilmistir. Wand/WeMod hizmet sartlarini ihlal edebilir.
  Kullanimdan dogacak hesap yaptirimlari, veri kaybi veya
  yasal sonuclardan gelistirici sorumlu tutulamaz.

  Ticari yazilimlarin lisans dogrulama mekanizmalarini
  atlatmak bircok ulkede yasal sinirlar icinde degildir.
  SORUMLULUK KULLANICIYA AITTIR.

================================================================
  Xllor  -  sorun mu var? issue ac.
================================================================
