# OTOCEP : Sim — Kurulum

Bu klasörde sadece `lib/`, `pubspec.yaml` ve proje kodları var.
`ios/` ve `android/` native klasörleri Flutter'ın kendi CLI'ı ile
üretilmesi gerekiyor (bunlar sende Flutter kurulu olduğu için 2 komutla hazır olur,
elle yazılan xcodeproj dosyaları %90 ihtimalle Xcode'da bozuk açılıyor, o yüzden bilerek dahil etmedim).

## Adımlar (Mac + Xcode + Flutter kurulu olmalı)

```bash
# 1) Zip'i aç, klasöre gir
cd otocep_sim

# 2) Native ios/android klasörlerini Flutter'a ürettir
flutter create --platforms=ios,android --org space.glockios .

# 3) Paketleri indir
flutter pub get

# 4) iOS Pod kurulumu
cd ios && pod install && cd ..

# 5) Simulator'de çalıştır (imza istemez)
flutter run
```

`flutter create .` komutu mevcut `lib/`, `pubspec.yaml` dosyalarına DOKUNMAZ,
sadece eksik olan `ios/`, `android/`, `test/` klasörlerini oluşturur.

## Uygulama adını ve portrait kilidini ayarlama

`flutter create` komutundan sonra:

**`ios/Runner/Info.plist`** dosyasını aç, şunları ekle/değiştir:

```xml
<key>CFBundleDisplayName</key>
<string>OTOCEP : Sim</string>

<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
</array>
<key>UISupportedInterfaceOrientations~ipad</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
</array>
```
(main.dart içinde zaten kod ile de portrait kilitledim, bu ekstra garanti.)

Eğer backend'in `https://glockios.space` yerine **http** (SSL'siz) çalışıyorsa,
Info.plist'e şunu da eklemen lazım yoksa istekler iOS tarafından bloklanır:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>glockios.space</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSIncludesSubdomains</key>
            <true/>
        </dict>
    </dict>
</dict>
```

## Backend adresi

`lib/utils/constants.dart` içinde tanımlı:
```dart
static const String baseUrl = "https://glockios.space/api";
```
Backend'in path yapısı farklıysa (örn. `/api/v1`) burayı güncelle.

## Backend'in sağlaması gereken endpoint'ler

- `POST /api/auth/register` → `{username, email, password}` → `{token, user}`
- `POST /api/auth/login` → `{email, password}` → `{token, user}`
- `GET  /api/vehicles/my-vehicles` → `[vehicle...]`
- `GET  /api/vehicles/market` → `[vehicle...]`
- `POST /api/vehicles/buy` → `{vehicleId}`
- `POST /api/vehicles/:id/sell` → `{sellingPrice}`
- `POST /api/inspection/inspect` → `{vehicleId, inspectionType}` → `{inspection: {...}}`
- `POST /api/garage/upgrade` → `{targetLevel}`
- `GET  /api/user/stats`
- `GET  /api/health` → sadece 200 dönmesi yeterli (splash ekranı bunu ping'liyor)

`user` objesi field isimleri: `id, username, email, balance, garage_level,
total_sold_vehicles, reputation_score` (snake_case, models bunu bekliyor).

## Test amaçlı (backend hazır değilse)

Backend henüz ayakta değilse uygulama splash ekranında
"Sunucuya ulaşılamıyor" uyarısı gösterip login ekranına geçer,
UI'ı yine de gezebilirsin ama login/veri çekme istekleri hata dönecektir —
bu normal, backend `glockios.space` üzerinde ayağa kalkınca otomatik çalışır.
