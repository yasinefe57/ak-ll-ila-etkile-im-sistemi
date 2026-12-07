# MediGuard AI — Proje Yol Haritası (`ROADMAP.md`)

## 1. Proje Özeti

**MediGuard AI: Akıllı İlaç Etkileşimi ve Reçete Risk Analizi Asistanı**, hastaların kullandığı ilaçlar ile klinik profil bilgilerini (yaş, kronik hastalıklar, böbrek/karaciğer durumu, alkol/besin alışkanlıkları) bir araya getirerek olası ilaç-ilaç, ilaç-hastalık ve ilaç-alkol/besin etkileşimlerini analiz eden **hibrit (Kural Motoru + Makine Öğrenmesi)** bir karar destek web uygulaması prototipidir.

Temel yetenekler:
- **Kapsamlı Klinik Bilgi Tabanı (v1.0 → v2.0):** SQLite üzerinde indekslenmiş başlangıç 52 ilaçtan **120+ yaygın Türkiye piyasa markası/etken maddeye** ve **120+ çift katmanlı etkileşim kuralına** (hem halk dili hem hekim terminolojisi) genişletilmiş bilgi tabanı.
- **Hibrit Analiz ve Türkçe Metin Ayrıştırma:** İkili ilaç kombinasyonları, 16+ kronik hastalık, 4 kademeli organ fonksiyonları ve 8+ besin/alkol/bitkisel tetikleyiciyi denetleyen kural motoru + Türkiye piyasa adlarını (*Coraspin, Majezik, Augmentin, Glifor* vb.) ve etken maddeleri yüksek doğrulukla yakalayan Türkçe metin ayrıştırıcı.
- **Açıklanabilir Yapay Zeka Risk Skoru:** Scikit-Learn regresyon modeli (v2.0'da `3.000+` sentetik vaka ile yeniden eğitilmiş) ile `0-100` arası risk skoru, risk kategorisi, **Feature Importance** tabanlı karar açıklaması ve model performans metrikleri (`R²`, `MAE`).
- **Halk Dostu Arayüz ve Çift PDF Rapor Sistemi:** Açık/Koyu tema, hızlı popüler ilaç seçici, **Vatandaş/Hasta Özeti** ve **Hekim/Tıbbi Detay** geçişli sonuç kartları, 4 gerçekçi demo senaryo, interaktif SVG ilaç etkileşim ağı, Recharts karar açıklama grafikleri, **Hasta Bilgilendirme PDF** ve **Hekim/Eczacı Klinik PDF** raporları.

> **Tıbbi Yasal Uyarı:** MediGuard AI yalnızca eğitim ve karar destek amaçlı bir yazılım prototipidir; profesyonel hekim veya eczacı değerlendirmesinin yerine geçmez.

---

## 2. Teknoloji Yığını ve Sabitlenen Sürümler

| Katman | Teknoloji | Hedef / Sabitlenen Sürüm | Kullanım Amacı |
| :--- | :--- | :--- | :--- |
| **Backend Çalışma Zamanı** | Python | `3.10+` | Sunucu ve ML geliştirme ortamı |
| **Web Çatısı** | FastAPI | `0.115.x` | Yüksek performanslı REST API ve OpenAPI (`/docs`) |
| **ASGI Sunucu** | Uvicorn | `0.32.x` | FastAPI sunucu çalıştırıcısı |
| **Veri Doğrulama** | Pydantic | `2.9.x` (v2) | Sıkı istek/yanıt şema doğrulaması |
| **ORM & Veritabanı** | SQLAlchemy + SQLite | `2.0.x` + SQLite 3 | İndeksli ilişkisel veri depolama (ham SQL yok) |
| **Makine Öğrenmesi** | Scikit-Learn | `1.5.x` | Risk skoru regresyon modeli ve Feature Importance |
| **Veri İşleme & Kayıt** | Pandas, NumPy, Joblib | `2.2.x`, `1.26.x / 2.1.x`, `1.4.x` | Sentetik veri üretimi, model eğitimi ve serileştirme |
| **Backend Test** | Pytest + HTTPX | `8.3.x`, `0.27.x` | Motor, ayrıştırıcı, ML ve API testleri |
| **Frontend Çekirdeği** | React + Vite | React `18.3.x`, Vite `5.4.x` | Hızlı SPA geliştirme ve derleme |
| **Stil & Tasarım** | Tailwind CSS | `3.4.x` | MedTech Açık/Koyu tema ve responsive tasarım |
| **İkon & Grafik** | Lucide-React, Recharts | `0.45x`, `2.13.x` | Hafif ikon seti ve Feature Importance grafikleri |
| **PDF Raporlama** | Temiz Türkçe PDF / Print Çıktısı | Yerleşik `@media print` / Türkçe font destekli PDF modülü | Türkçe karakter bozulması olmadan rapor indirme |
| **Çalıştırma & Paketleme** | `baslat.bat` + `README.md` | Windows 10/11 | Tek tıkla yerel başlatma ve kurulum dokümantasyonu |

---

## 3. Planlanan Proje Dizin Yapısı

```text
.
├── AI_RULES.md                  # Zorunlu geliştirme, güvenlik, performans ve token kuralları
├── ROADMAP.md                   # Proje özeti, teknoloji yığını ve faz durum tablosu
├── README.md                    # Kurulum, kullanım ve sunum kılavuzu (Faz 7)
├── baslat.bat                   # Windows tek tıkla başlatıcı (Faz 7)
├── .env.example                 # Ortam değişkeni şablonu (Faz 0)
├── .gitignore                   # Git dışlama kuralları (Faz 0)
├── docs/
│   └── fazlar/                  # Token-dostu faz görev dosyaları (faz-0.md ... faz-12.md)
├── backend/
│   ├── requirements.txt
│   ├── app/
│   │   ├── config.py
│   │   ├── database.py
│   │   ├── models.py
│   │   ├── schemas.py
│   │   ├── seed_data.py
│   │   ├── main.py
│   │   ├── routers/             # analysis, drugs, history, model_info
│   │   └── services/            # interaction_engine, text_parser, ml_model
│   ├── ml/
│   │   ├── train_model.py
│   │   └── artifacts/           # risk_model.pkl, model_metadata.json
│   └── tests/
└── frontend/
    ├── package.json
    ├── index.html
    └── src/
        ├── api/
        ├── components/
        ├── context/
        ├── data/
        ├── hooks/
        ├── pages/
        └── utils/
```

---

## 4. Faz Durum Tablosu

> **Çalışma Kuralı:** Her oturumda yalnızca `AI_RULES.md` ve aktif fazın `docs/fazlar/faz-X.md` dosyası okunur. Bir faz tamamlanıp kullanıcı onayı alınmadan sonraki faza geçilmez.

### v1.0 — Temel Sistem (Tamamlandı)

| Faz | Faz Başlığı | Faz Dosyası | Durum | Önerilen Commit Örneği |
| :---: | :--- | :--- | :---: | :--- |
| **Faz 0** | Proje İskeleti ve Ortam Kurulumu | [faz-0.md](docs/fazlar/faz-0.md) | ✅ Tamamlandı | `chore(faz-0): proje iskeleti ve gelistirme ortami kuruldu` |
| **Faz 1** | Veritabanı Mimarisi ve Zengin İlaç Veri Seti | [faz-1.md](docs/fazlar/faz-1.md) | ✅ Tamamlandı | `feat(faz-1): SQLite veritabani semasi ve ilac veri seti eklendi` |
| **Faz 2** | Hibrit Analiz Motoru ve Metin Ayrıştırıcı | [faz-2.md](docs/fazlar/faz-2.md) | ✅ Tamamlandı | `feat(faz-2): etkilesim analiz motoru ve Turkce metin ayristirici eklendi` |
| **Faz 3** | Makine Öğrenmesi Risk Skoru Modeli | [faz-3.md](docs/fazlar/faz-3.md) | ✅ Tamamlandı | `feat(faz-3): sentetik veri uretimi ve ML risk skoru modeli eklendi` |
| **Faz 4** | Güvenli ve Hızlı FastAPI Backend | [faz-4.md](docs/fazlar/faz-4.md) | ✅ Tamamlandı | `feat(faz-4): guvenli FastAPI REST uc noktalari ve model onbellegi eklendi` |
| **Faz 5** | Modern Frontend Çekirdeği ve Ana Analiz Ekranı | [faz-5.md](docs/fazlar/faz-5.md) | ✅ Tamamlandı | `feat(faz-5): MedTech arayuz cekirdegi ve ana analiz ekrani eklendi` |
| **Faz 6** | Görselleştirme, PDF Rapor ve Yönetim Ekranları | [faz-6.md](docs/fazlar/faz-6.md) | ✅ Tamamlandı | `feat(faz-6): etkilesim agi, ML grafigi, PDF rapor ve yonetim ekranlari eklendi` |
| **Faz 7** | Güvenlik/Performans Denetimi, Test ve Paketleme | [faz-7.md](docs/fazlar/faz-7.md) | ✅ Tamamlandı | `chore(faz-7): guvenlik-performans denetimi, baslat.bat ve README eklendi` |

### v2.0 — Kapsamlı Veri Genişletme, Halk Dili & Hekim Raporu (Tamamlandı)

| Faz | Faz Başlığı | Faz Dosyası | Durum | Önerilen Commit Örneği |
| :---: | :--- | :--- | :---: | :--- |
| **Faz 8** | Zengin Türkiye İlaç Kütüphanesi ve Genişletilmiş Etkileşim Kuralları | [faz-8.md](docs/fazlar/faz-8.md) | ✅ Tamamlandı | `feat(faz-8): 120+ Turkiye ilac kutuphanesi ve cift dilli etkilesim kurallari eklendi` |
| **Faz 9** | Detaylı Hasta Profili: Kronik Hastalıklar, Organ Fonksiyonları ve Besin/Yaşam Tarzı | [faz-9.md](docs/fazlar/faz-9.md) | ✅ Tamamlandı | `feat(faz-9): genisletilmis hasta profili, kademeli organ riskleri ve v2 ML modeli eklendi` |
| **Faz 10** | Halk Dostu Profesyonel Arayüz ve Çift Görünümlü Sonuç Kartları | [faz-10.md](docs/fazlar/faz-10.md) | ✅ Tamamlandı | `feat(faz-10): halk dostu giris paneli, cift gorunumlu sonuclar ve 4 demo senaryosu eklendi` |
| **Faz 11** | Çift PDF Rapor Sistemi (Hasta Özeti Raporu & Hekim Konsültasyon Raporu) | [faz-11.md](docs/fazlar/faz-11.md) | ✅ Tamamlandı | `feat(faz-11): hasta bilgilendirme ve hekim klinik PDF rapor sistemi eklendi` |
| **Faz 12** | v2.0 Performans Optimizasyonu, Güvenlik Kontrolü ve Tam Test | [faz-12.md](docs/fazlar/faz-12.md) | ✅ Tamamlandı | `chore(faz-12): v2.0 performans-guvenlik dogrulamasi ve dokumantasyon guncellendi` |

**Durum Göstergeleri:** `⬜ Beklemede` · `🔄 Devam Ediyor` · `✅ Tamamlandı`
