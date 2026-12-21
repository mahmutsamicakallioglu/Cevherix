# Cevherix
> **Canlı Web Demo (Kurulumsuz İncele / Oyna):** [https://mahmutsamicakallioglu.github.io/Cevherix/](https://mahmutsamicakallioglu.github.io/Cevherix/)
Seviye tabanlı 3'lü eşleştirme (Match-3) bulmaca oyunu ve skor takip uygulaması.

## Grup Bilgileri — Cevher Bilişim

| Ad | Soyad | Öğrenci Numarası | GitHub |
| :--- | :--- | :--- | :--- |
| Mahmut Sami | Çakallıoğlu | 240508013 | [@mahmutsamicakallioglu](https://github.com/mahmutsamicakallioglu) |
| Hasan Baki | Akçael | 240508019 | [@hasanbakiakcael](https://github.com/hasanbakiakcael) |
| Nisa Kübra | Ceyhan | 240508005 | [@nisakubraceyhan](https://github.com/nisakubraceyhan) |

## Projenin Amacı

Cevherix, kullanıcıların seviye bazlı 3'lü eşleştirme bulmacaları oynayabildiği, kişisel maç geçmişini cihazında kalıcı olarak saklayabildiği ve global liderlik tablosunda diğer oyuncularla puanlarını karşılaştırabildiği bir Flutter mobil oyunudur.

## Temel Özellikler

- **Seviye Haritası ve Detayları:** Oynanabilir bölümleri hedef puan, hamle sınırı ve kazanılan yıldızlarla görüntüleme.
- **8x8 Oyun Tahtası:** Renkli cevher taşlarıyla 3'lü eşleştirme oynanışı, anlık skor ve hamle takibi.
- **Global Skor Tablosu ve Günlük Görev:** Oyuncu sıralamasını listeleme, ada göre arama ve hata/yenileme yönetimi.
- **Ayarlar ve Maç Geçmişi:** Oyuncu adı düzenleme, ses/karanlık mod tercihleri ve son oynanan maçların özeti.

## Planlanan Teknolojiler ve Paketler

- **Flutter & Dart** (Arayüz ve 2B oyun tahtası bileşenleri)
- **`http`** (Global skor tablosu ve günlük görevler için REST API iletişimi)
- **`provider`** (Uygulama genelinde durum yönetimi)
- **`sqflite`** (Kişisel maç geçmişi için yerel SQLite veritabanı)
- **`shared_preferences`** (Oyuncu adı, ses ve tema tercihlerinin saklanması)

> **Aşama 1 Durumu:** Bu aşamada temel kullanıcı arayüzleri ve ekranlar arası gezinme altyapısı geçici örnek (`mock`) verilerle geliştirilmiştir. Gerçek REST API ve yerel veritabanı entegrasyonu sonraki aşamalarda eklenecektir.

## Klasör Yapısı

- `lib/main.dart` — Uygulama başlangıç noktası, tema ve `NavigationBar` gezinme yapısı
- `lib/screens/` — Uygulama ekranları (`levels_screen`, `level_detail_screen`, `game_screen`, `leaderboard_screen`, `settings_screen`)
- `lib/widgets/` — Tekrar kullanılabilir ortak bileşenler (`gem_tile`, `level_card`)
- `lib/models/` — Veri modelleri (`gem_type`, `level_model`, `score_entry`)
- `lib/services/` — Örnek veri ve sonraki aşamalarda API/veritabanı servisleri
- `lib/providers/` — Durum yönetimi sınıfları (sonraki aşamalar için)
- `test/` — Test dosyaları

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
3. Bağlı bir emülatör veya cihazda uygulamayı başlatın:
   ```bash
   flutter run
   ```