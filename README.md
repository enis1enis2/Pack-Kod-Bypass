# Pack-Kod-Bypass (Taşınabilir Sürüm)

Kodland Launcher'ı her seferinde açmadan Minecraft'ı **doğrudan bir sunucuya** veya **ana menüye** başlatmak için hazırlanmış, hafif ve taşınabilir Windows betikleri (`.bat` + PowerShell).

Mantık basit: Launcher ile oyunu bir kez açarsınız, betik oyunun gerçek başlatma komutunu kaydeder, sonraki seferlerde oyun bu kayıtlı komutla launcher olmadan başlatılır.

---

## Depodaki Dosyalar

| Dosya | Ne yapar? |
| :--- | :--- |
| `Kodland - 1 Capture Game Command.bat` / `.ps1` | Çalışan oyunun (java/javaw) komut satırını yakalar ve `join-template.txt` olarak kaydeder. |
| `Kodland - 2 Join Server.bat` / `.ps1` | Kayıtlı komutu kullanarak oyunu doğrudan girdiğiniz sunucuya bağlanacak şekilde başlatır. |
| `Kodland - 3 Open Main Menu.bat` / `.ps1` | Kayıtlı komuttan hızlı oynama (Quick Play) argümanlarını çıkarıp oyunu ana menüde açar. |
| `Kodland - Join della-implants.bat` | `della-implants` sunucusu için hazır kısayol örneği. |

Her `.bat` dosyası yalnızca aynı adlı `.ps1` dosyasını çalıştıran küçük bir sarmalayıcıdır. `.bat` dosyaları PowerShell'i `-ExecutionPolicy Bypass` ile başlatır, bu yüzden çift tıklamak yeterlidir.

> **Önemli:** Her `.bat` dosyası, adındaki `.ps1` dosyasıyla **aynı klasörde** olmalıdır. Dosya adlarını değiştirirseniz ikisini birlikte değiştirin.

---

## Gereksinimler

* **İşletim sistemi:** Windows 10 / 11
* **PowerShell:** 5.1 veya üstü (Windows ile birlikte gelir)
* **Minecraft sürümü:** Hızlı oynama (`--quickPlayMultiplayer`) Minecraft **1.20 ve sonrasında** vardır. Daha eski sürümlerde sunucuya doğrudan bağlanma çalışmaz.
* **Yetki:** Normal kullanıcı yetkisi yeterlidir, yönetici gerekmez.
* Kodland Launcher bu bilgisayarda kurulu olmalı ve oyunu en az bir kez başlatabilmelisiniz.

---

## Kullanım

### Adım 1: Oyun komutunu yakalayın (bir kez yapılır)

1. Normal **Kodland Launcher**'ı açın ve **Oyna**'ya basın.
2. Oyunun tamamen açılmasını bekleyin (bir dünyanın içinde olmanız yeterli).
3. Oyun **açıkken** `Kodland - 1 Capture Game Command.bat` dosyasına çift tıklayın.
4. `Captured command line from PID ...` ve `Saved to: ...` satırlarını görürseniz işlem tamamdır. Enter'a basıp pencereyi kapatın.
5. Şimdi oyunu kapatabilirsiniz.

Oyun çalışmıyorsa betik "The game is not running yet." uyarısını verir. Oyunu açıp tekrar deneyin.

### Adım 2a: Sunucuya doğrudan girin

1. `Kodland - 2 Join Server.bat` dosyasına çift tıklayın.
2. Sunucu adresini `host:port` biçiminde yazın (ör. `mc.example.com:25565`).
3. Oyun launcher açılmadan başlar ve sunucuya bağlanır.

Ayrıntılar:

* Girdiğiniz adres `join-address.txt` dosyasına kaydedilir. Bir sonraki çalıştırmada adres köşeli parantez içinde önerilir (`Server address [mc.example.com:25565]:`). Sadece **Enter**'a basmanız yeterlidir.
* Adresi komut satırından da verebilirsiniz, soru sorulmaz:

  ```bat
  "Kodland - 2 Join Server.bat" mc.example.com:25565
  ```

### Adım 2b: Ana menüyü açın

`Kodland - 3 Open Main Menu.bat` dosyasına çift tıklayın. Betik kayıtlı komuttaki `--quickPlaySingleplayer`, `--quickPlayMultiplayer` ve `--quickPlayRealms` argümanlarını çıkarır, böylece oyun doğrudan başlık ekranında açılır.

---

## Ne Zaman Adım 1'i Yeniden Yapmalıyım?

Kayıtlı komut belirli bir duruma ait bir anlık görüntüdür. Şu durumlarda **Adım 1'i tekrarlayın**:

* Launcher veya oyun güncellendiğinde, Java sürümü değiştiğinde ya da modlar/profil değiştiğinde.
* `Captured Java executable not found: ...` hatasını aldığınızda (Java'nın yolu değişmiş demektir).
* Oyun açılıyor ama hesabınızla giriş yapamıyor ya da sunucu sizi reddediyorsa. Yakalanan komut, oturum jetonunu (`--accessToken`) içerebilir ve jetonlar belirli bir süre sonra geçersiz olur.
* Betikleri başka bir bilgisayara taşıdığınızda. Yollar kullanıcıya ve makineye özeldir, her bilgisayarda yeniden yakalayın.

---

## Güvenlik Uyarısı

`join-template.txt`, oyunun tam başlatma komutunu **düz metin** olarak içerir. Bu komut kullanıcı adınızı, UUID'nizi ve çoğu zaman oturum jetonunuzu barındırır.

* Bu dosyayı **kimseyle paylaşmayın**, GitHub'a yüklemeyin, ekran görüntüsünü yayınlamayın.
* Betikleri depo olarak yayınlıyorsanız `join-template.txt` ve `join-address.txt` dosyalarını `.gitignore`'a ekleyin:

  ```gitignore
  join-template.txt
  join-address.txt
  ```

---

## Dosyalar Nerede Saklanır? (Taşınabilir Yol Çözümleme)

Betiklerde sabit kullanıcı adı veya sürücü harfi yoktur. Yollar çalışma anında bulunur.

### Veri klasörü (`join-template.txt` ve `join-address.txt`)

**Üç betik de** veri klasörünü aynı sırayla arar:

1. `KODLAND_DATA_DIR` ortam değişkeni (klasör varsa).
2. Betiklerin yanında `join-template.txt` varsa betik klasörü (`%PSScriptRoot%`).
3. `%APPDATA%\KodlandLauncher`
4. `%LOCALAPPDATA%\KodlandLauncher`
5. `%USERPROFILE%\AppData\Roaming\KodlandLauncher`
6. Hiçbiri yoksa: Adım 1 çalışan `java.exe` / `javaw.exe` komut satırındaki `...\KodlandLauncher` yolunu dener, o da yoksa betik klasörünü kullanır. Adım 2 ve 3 doğrudan betik klasörüne düşer.

Böylece Adım 1'in yazdığı dosya ile Adım 2 ve 3'ün okuduğu dosya her zaman aynıdır. Betik klasörüne taşınabilir bir `join-template.txt` koyarsanız (ya da Adım 1'i orada çalıştırıp oluşturursanız), üç betik de onu kullanır.

### Oyun çalışma klasörü

Oyun şu klasörde başlatılır:

1. Kayıtlı komuttaki `--gameDir` değeri (klasör varsa).
2. `<veri klasörü>\instances\kodland-course-default`
3. `<veri klasörü>\instances` içindeki ilk klasör.
4. Veri klasörünün kendisi, o da yoksa betik klasörü.

### Başka bir klasörü zorlamak

Launcher verileriniz standart yerde değilse, ortam değişkenini kalıcı olarak ayarlayın:

```bat
setx KODLAND_DATA_DIR "D:\Oyunlar\KodlandLauncher"
```

(Yeni açılan pencerelerde geçerli olur.)

---

## `.bat` Sarmalayıcıları Hakkında

* `pushd "%~dp0"` ile betiğin klasörüne geçer. Bu sayede herhangi bir klasörden, sürücüden, USB'den veya ağ paylaşımından (UNC) çalışır.
* PowerShell'i `%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe` yolundan çalıştırır. Bulunamazsa `PATH` üzerindeki `powershell.exe`'ye düşer.
* Verilen tüm argümanlar (`%*`) `.ps1` dosyasına iletilir ve çıkış kodu aynen döndürülür.

---

## Sorun Giderme

| Belirti | Çözüm |
| :--- | :--- |
| `The game is not running yet.` | Oyunu launcher'dan açın, dünyaya girin, sonra Adım 1'i çalıştırın. |
| `No captured game command found.` | Henüz Adım 1 yapılmamış ya da betikler başka bir klasörde arıyor. Çıktıdaki `Checked:` yoluna bakın. |
| `Captured Java executable not found` | Java yolu değişmiş. Adım 1'i yeniden yapın. |
| Oyun açılıyor ama sunucuya bağlanmıyor | Adresin `host:port` biçiminde olduğunu ve Minecraft sürümünüzün 1.20+ olduğunu kontrol edin. |
| Sunucu giriş yapmama izin vermiyor / oturum hatası | Jeton süresi dolmuş olabilir. Adım 1'i yeniden yapın. |
| Betik hiç başlamıyor veya pencere anında kapanıyor | `.bat` ve `.ps1` dosyalarının aynı klasörde ve adlarının eşleştiğinden emin olun. |
| `.ps1` dosyasına çift tıklayınca açılmıyor | `.ps1` dosyalarını doğrudan değil, `.bat` dosyalarıyla çalıştırın. |

`.ps1` dosyalarını doğrudan PowerShell'den çalıştırmak isterseniz ve yürütme ilkesi engelliyorsa:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

`.bat` dosyalarını kullanıyorsanız buna gerek yoktur.

---

## Bilinen Sınırlamalar

* Adım 2 ve 3, kayıtlı komuttaki tüm Quick Play argümanlarını (`--quickPlaySingleplayer`, `--quickPlayMultiplayer`, `--quickPlayRealms`) temizler. Adım 3 ayrıca eski tarz `--server` / `--port` argümanlarını **çıkarmaz**. Bu argümanlarla başlatılmış bir oyundan yakalama yaptıysanız ana menü yerine sunucuya girebilir. Bu durumda Adım 1'i ana menüden ya da tek oyunculu bir dünyadan yapın.
* Betik, çalışan Java işlemleri arasında Kodland/Fabric/Minecraft ile eşleşen **ilkini** yakalar. Aynı anda birden fazla örnek açıksa hangisinin yakalanacağı belirsizdir.
* Launcher'ın kendi güncellemeleri sonrası başlatma komutu değişebilir. Bu durumda Adım 1'i tekrarlayın.
