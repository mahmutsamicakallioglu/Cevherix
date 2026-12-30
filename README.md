# Cevherix

> **Canlı Web Demo (Kurulumsuz İncele / Oyna):** [https://mahmutsamicakallioglu.github.io/Cevherix/](https://mahmutsamicakallioglu.github.io/Cevherix/)

Seviye tabanlı 3'lü eşleştirme (Match-3) bulmaca oyunu, REST API destekli global liderlik tablosu ve `Provider` durum yönetimi uygulaması.

## Grup Bilgileri — Cevher Bilişim

| Ad | Soyad | Öğrenci Numarası | GitHub |
| :--- | :--- | :--- | :--- |
| Mahmut Sami | Çakallıoğlu | 240508013 | [@mahmutsamicakallioglu](https://github.com/mahmutsamicakallioglu) |
| Hasan Baki | Akçael | 240508019 | [@hasanbakiakcael](https://github.com/hasanbakiakcael) |
| Nisa Kübra | Ceyhan | 240508005 | [@nisakubraceyhan](https://github.com/nisakubraceyhan) |

## Projenin Amacı ve Aşama 2 Kapsamı

Cevherix, kullanıcıların 8x8 kristal oyun tahtasında seviye bazlı 3'lü eşleştirme bulmacaları oynayabildiği, REST API üzerinden gerçek oyuncu sıralamasını ve günlük görevleri çekebildiği, sunucu taraflı arama ve filtreleme yapabildiği ve `Provider` (`ChangeNotifier`) ile tüm ekranlar arasında canlı durum paylaşımı sağlayan bir Flutter uygulamasıdır.

## Kullanılan REST API (DummyJSON)

- **API Adı:** DummyJSON REST API
- **Resmi Dokümantasyon:** [https://dummyjson.com/docs](https://dummyjson.com/docs)
- **Temel URL (Base URL):** `https://dummyjson.com`
- **Kimlik Doğrulama:** Gerektirmez (Açık/Public REST API, hassas API anahtarı yoktur)

| İşlem | HTTP Metodu | Endpoint | Kullanım Amacı |
| :--- | :--- | :--- | :--- |
| Liderlik Tablosu Listeleme | `GET` | `/users?limit=15` | Global oyuncu listesini ve avatar görsellerini (`Image.network`) çekme |
| Sunucu Taraflı Oyuncu Arama | `GET` | `/users/search?q={query}` | Arama sorgusuna göre sunucu üzerinde oyuncu arama (450ms debounce) |
| Oyuncu Detay Bilgisi | `GET` | `/users/{id}` | Seçilen oyuncunun profil detaylarını (`PlayerDetailScreen`) görüntüleme |
| Günlük Görev | `GET` | `/todos/random` | Liderlik ekranındaki dinamik günlük görev kartını yükleme |
| HTTP Hata Durumu Doğrulama | `GET` | `/http/503` | Gerçek HTTP 503 yanıtı ile Hata + **Tekrar Dene** akışını doğrulama |

## Kullanılan Paketler ve Teknolojiler

- **Flutter & Dart** (`sdk: '>=3.4.3 <4.0.0'`, Material 3 açık/koyu tema)
- **`http: ^1.2.2`** (REST API `GET` istekleri, durum kodu kontrolü, `timeout` ve hata yönetimi)
- **`provider: ^6.1.2`** (`MultiProvider`, `ChangeNotifier`, `Consumer`, `context.watch`, `context.read`)
- *(Aşama 3 için planlanan: `sqflite` ve `shared_preferences` ile yerel kalıcı depolama)*

## Klasör Yapısı

```text
lib/
├── main.dart
├── models/
│   ├── daily_quest.dart
│   ├── gem_type.dart
│   ├── level_model.dart
│   └── score_entry.dart
├── services/
│   ├── cevherix_api_service.dart
│   └── mock_data.dart
├── providers/
│   ├── game_state_provider.dart
│   └── leaderboard_provider.dart
├── screens/
│   ├── game_screen.dart
│   ├── leaderboard_screen.dart
│   ├── level_detail_screen.dart
│   ├── levels_screen.dart
│   ├── player_detail_screen.dart
│   └── settings_screen.dart
└── widgets/
    ├── api_state_widgets.dart
    ├── gem_tile.dart
    └── level_card.dart
```

## Kurulum ve Çalıştırma

1. Depoyu bilgisayarınıza klonlayın:
   ```bash
   git clone https://github.com/mahmutsamicakallioglu/Cevherix.git
   cd Cevherix
   ```
2. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```
3. Birim ve widget testlerini çalıştırın:
   ```bash
   flutter test
   ```
4. Bağlı bir cihazda veya Chrome üzerinde uygulamayı başlatın:
   ```bash
   flutter run
   ```
