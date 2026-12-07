# MediGuard AI v2.0 — Akıllı İlaç Etkileşimi ve Reçete Risk Analizi Asistanı

**MediGuard AI v2.0**, hastaların kullandığı ilaçlar ile detaylı klinik profil bilgilerini (yaş, 16+ kronik hastalık, 4 organ sistemi için kademeli fonksiyon durumu, gebelik, 3 kademeli alkol düzeyi ve 8 besin/bitkisel tetikleyici) bir araya getirerek olası **ilaç-ilaç**, **ilaç-hastalık/organ** ve **ilaç-alkol/besin** etkileşimlerini analiz eden **hibrit (Kural Motoru + Makine Öğrenmesi)** ve **çift dilli (Halk Dili + Hekim Terminolojisi)** bir klinik karar destek web uygulaması prototipidir.

> **Tıbbi Yasal Uyarı:** MediGuard AI yalnızca eğitim ve karar destek amaçlı geliştirilmiş bir yazılım prototipidir. Üretilen risk skorları, etkileşim uyarıları ve PDF raporları **profesyonel hekim veya eczacı değerlendirmesinin yerine geçmez**. İlaç tedavinizde değişiklik yapmadan önce mutlaka sağlık uzmanınıza danışınız.

---

## Temel Özellikler (v2.0)

- **Kapsamlı Türkiye İlaç Kütüphanesi ve Çift Dilli Bilgi Tabanı (SQLite + SQLAlchemy 2.x):**
  - İndekslenmiş **166 yaygın Türkiye piyasa markası ve etken madde** (`Parol`, `Majezik`, `Coraspin`, `Coumadin`, `Augmentin`, `Glifor`, `Nexium`, `Beloc`, `Arveles`, `Delix`, `Aldactone`, `Norvasc`, `Ator`, `Ventolin` vb.) — her ilaç için INN etken madde, piyasa isimleri, ilaç grubu, sade halk açıklaması, tıbbi özet, dar terapötik indeks ve renal/hepatik risk bayrakları.
  - **191 çift katmanlı etkileşim kuralı** (`Kritik`, `Yüksek`, `Orta`, `Düşük`): her kural hem vatandaşın anlayacağı **sade Türkçe özet/belirti/günlük öneri** hem de hekim/eczacı için **PK/PD mekanizma (CYP450, QT, hiperkalemi, GİS kanama) ve klinik yönetim** katmanlarına sahiptir.
  - Mevcut v1.0 veritabanlarını veri kaybı olmadan yükselten **idempotent şema migrasyonu** ve **upsert seed** altyapısı.
- **Detaylı Hasta Profili ve Hibrit Analiz Motoru:**
  1. **16+ Kronik Hastalık & 4 Kademeli Organ Profili:** 4 kategoriye ayrılmış ve anlık aranabilir 16+ kronik hastalık; **Böbrek** (4 kademe: *Normal → Hafif → Orta-İleri → Diyaliz*), **Karaciğer** (3 kademe), **Mide/Sindirim** (3 kademe) ve **Kalp/Dolaşım** (3 kademe) hassasiyet seçicileri; **3 kademeli alkol düzeyi** ve **8 besin/bitkisel/sigara tetikleyicisi** (greyfurt, K vitamini yeşil sebzeler, süt/kalsiyum/demir, potasyum/tuz ikamesi, sarı kantaron/bitkisel çaylar, yoğun kafein, sigara, alkol).
  2. **Deterministik Klinik Kural Motoru:** Çift yönlü ilaç-ilaç kombinasyonlarını, hastalık/organ çakışmalarını, kademeli organ risk yükseltmelerini ve besin/bitkisel etkileşimlerini tarayarak şiddet sırasına göre raporlar.
  3. **Açıklanabilir Makine Öğrenmesi Risk Skoru (Scikit-Learn v2.0):** `3.500` sentetik klinik vaka ve `15` klinik özellik üzerinde eğitilen **Gradient Boosting Regresyon Modeli (v2.0)** (`R² = 0,9897`, `MAE = 2,50 puan`, `RMSE = 3,81 puan`) ile `0-100` arası risk skoru, risk kategorisi (`Düşük Risk`, `Orta Risk`, `Yüksek Risk`, `Kritik Risk`) ve **Feature Importance** tabanlı vaka bazlı karar açıklaması üretir.
- **Halk Dostu Arayüz ve Vatandaş / Hekim Çift Görünümü:**
  - **Halkın Sık Kullandığı İlaçlar** (14 popüler Türkiye markasını tek tıkla ekleme) ve `250ms` debounce destekli kutu adı / etken madde araması.
  - **Türkçe Reçete Metni Ayrıştırıcı:** *"Sabah aç karnına 1x1 Coraspin 100mg ve akşam Coumadin 5mg kullanıyorum. Diz ağrısı için Majezik 100mg alıyorum."* gibi serbest Türkçe metinlerden büyük/küçük harf ve Türkçe karakter (`ğ, ü, ş, ı, İ, ö, ç`) duyarsız biçimde ilaçları ve dozları otomatik ayıklar.
  - **Çift Modlu Sonuç Kartları:** Varsayılan olarak sade **Hasta Özeti** (*Ne Olabilir? / Hangi Belirtilere Dikkat Etmeli? / Ne Yapmalısınız?*) gösterilir; tek tıkla kart bazında veya topluca **Hekim / Tıbbi Detay** (INN etken maddeler, farmakolojik sınıf, PK/PD mekanizma, klinik izlem) görünümüne geçilebilir.
- **Çift PDF Rapor Sistemi ve İnteraktif Görselleştirme:**
  - **Hasta Bilgilendirme Raporu (Sade Dil PDF):** Büyük puntolu, jargonsuz evde kullanım özeti, acil durum uyarı kutusu ve günlük ilaç/besin kontrol listesi.
  - **Hekim / Eczacı Klinik Konsültasyon Raporu (Tıbbi Dil PDF):** Kurumsal klinik üst bilgi, 4 organ profili tablosu, INN etken madde & DTİ/organ risk tablosu, şiddet sıralı PK/PD etkileşim tablosu ve ML katkı dökümü.
  - Her iki rapor tarayıcının yerel UTF-8 vektörel `@media print` motoru ile `ğ, ü, ş, ı, İ, ö, ç` karakterlerini eksiksiz korur ve koyu tema aktifken otomatik beyaz A4 baskı görünümüne geçer.
  - Bağımlılıksız **SVG İnteraktif İlaç Etkileşim Ağı** ve **Recharts** Feature Importance / vaka katkı grafikleri.
- **Tam Kapsamlı Yönetim Ekranları & 4 Gerçekçi Klinik Demo Senaryosu:**
  - **Açık / Koyu Tema** desteği; mobil (`375px`), tablet (`768px`) ve masaüstü (`1440px`) uyumlu responsive MedTech tasarım.
  - **Geçmiş Analizler** ekranı (listeleme, detay modalı, hem Hasta hem Hekim PDF dışa aktarımı, silme) ve **İlaç Kütüphanesi (CRUD)** ekranı.

---

## Hibrit Sistem Mimarisi

```text
[React + Vite Frontend (:5173)]
        │  (Strict CORS: http://localhost:5173)
        ▼
[FastAPI REST API v2.0 (:8000)]  ──► FastAPI Lifespan: DB init + v2 Migrasyon + Seed + ML Model RAM Önbelleği
   ├── /api/parse-text           ──► Türkçe Reçete Metni Ayrıştırıcı (Normalizasyon + Piyasa Markası Eşleme)
   ├── /api/analyze              ──► 1) Deterministik Çift Dilli Kural Motoru (SQLAlchemy 2.x ORM / SQLite)
   │                             ──► 2) Bellek İçi Scikit-Learn v2.0 Modeli (0-100 Risk Skoru + Katkı Faktörleri)
   │                             ──► 3) İnteraktif Graf Verisi + Geçmiş Analiz Kaydı
   ├── /api/drugs (CRUD)         ──► 166 İlaçlık İndeksli Türkiye İlaç Kütüphanesi Yönetimi
   ├── /api/history              ──► Geçmiş Analiz Kayıtları, Kademeli Organ Özeti ve Tam Detaylar
   └── /api/model-info           ──► v2.0 Model Algoritması, R², MAE, RMSE ve 15 Özellik Önem Sıralaması
```

### Güvenlik ve Performans Doğrulama Özeti

- **SQL Enjeksiyon Koruması:** Ham SQL metin birleştirmesi yoktur; tüm sorgular **SQLAlchemy 2.x ORM** ve parametreli ifadelerle yürütülür; şema migrasyonu sabit DDL deyimleriyle idempotent biçimde yapılır.
- **Sıkı Girdi Doğrulaması & CORS:** Tüm v1 ve v2 hasta profili alanları **Pydantic v2** ile sıkı doğrulanır ve geçersiz girdilerde standart Türkçe `422` hata yanıtı döner; CORS politikası açık uçlu (`*`) bırakılmaz ve varsayılan yalnızca `http://localhost:5173` adresine izin verir.
- **Güvenli Hata Yönetimi & XSS Koruması:** Global hata yakalayıcılar Python stack-trace veya iç dosya yollarını sızdırmaz; frontend tarafında `dangerouslySetInnerHTML`, `innerHTML` veya `eval` kullanılmaz; kalıcı tıbbi yasal uyarı tüm ekranlarda ve her iki PDF raporunda görünürdür.
- **Ölçülen Performans ve SQLite İndeksleri (166 İlaç & 191 Kural):**
  - SQLite tablolarında `10` açık performans indeksi (`drugs`: 5, `interactions`: 4, `analysis_history`: 1) + `2` benzersiz indeks aktiftir; `EXPLAIN QUERY PLAN` tüm temel sorgularda indeks kullanımını doğrular.
  - v2.0 ML modeli FastAPI `lifespan` ile belleğe tek seferde yüklenir; istek başına disk okuması (`joblib.load`) yapılmaz.
  - Sıcak önbellek ortalama yanıt süreleri: `/api/drugs?q=...` `~13 ms` (`< 100 ms`), `/api/parse-text` `~52 ms` (`< 100 ms`), `/api/analyze` (6 ilaç + tam v2 profili) `~21 ms` (`< 250 ms`), `/api/history` `~8 ms`.

---

## Teknoloji Yığını

| Katman | Teknoloji | Sürüm / Açıklama |
| :--- | :--- | :--- |
| **Backend** | Python, FastAPI, Uvicorn | Python `3.10+`, FastAPI `0.115.x` (`v2.0.0`), Uvicorn `0.32.x` |
| **Doğrulama & Ayar** | Pydantic v2, pydantic-settings | Sıkı v2 hasta profili, organ kademesi ve ortam değişkeni doğrulaması |
| **Veritabanı & ORM** | SQLAlchemy `2.0.x` + SQLite 3 | 10 açık indeksli 3 tablo (`drugs`, `interactions`, `analysis_history`) + idempotent v2 migrasyonu |
| **Makine Öğrenmesi** | Scikit-Learn `1.5.x`, Pandas, NumPy, Joblib | `GradientBoostingRegressor` v2.0 (`3.500` vaka, `R² = 0,9897`, `MAE = 2,50`, `RMSE = 3,81`) |
| **Backend Testleri** | Pytest `8.3.x`, HTTPX `0.27.x` | **63** otomatik birim, migrasyon, performans, güvenlik ve uçtan uca API testi |
| **Frontend** | React `18.3.x`, Vite `5.4.x`, Tailwind CSS `3.4.x` | Açık/Koyu tema, Vatandaş/Hekim çift görünümü, responsive MedTech UX |
| **Görselleştirme** | Özel SVG Ağı, Recharts `2.13.x`, Lucide-React | Hafif, bağımsız grafik ve etkileşim ağı |
| **Çift PDF Raporlama** | Yerleşik `@media print` Türkçe Rapor Modülü | Hasta Özeti & Hekim Klinik Raporu (`ğ, ü, ş, ı, İ, ö, ç` tam destekli A4 çıktı) |

---

## Klasör Yapısı

```text
.
├── AI_RULES.md                  # Güvenlik, performans, çift dilli iletişim ve UX kuralları
├── ROADMAP.md                   # Faz 0 – Faz 12 yol haritası ve durum tablosu
├── README.md                    # Kurulum, mimari, API ve sunum kılavuzu
├── baslat.bat                   # Windows tek tıkla başlatıcı ve --check doğrulama betiği
├── .env.example                 # Ortam değişkenleri şablonu
├── .gitignore                   # Git dışlama kuralları (.env, .venv, *.db vb.)
├── docs/
│   └── fazlar/                  # Faz 0 – Faz 12 görev ve tamamlanma dokümanları
├── backend/
│   ├── requirements.txt         # Backend Python bağımlılıkları
│   ├── app/
│   │   ├── config.py            # Ortam değişkenleri ve sıkı CORS doğrulaması
│   │   ├── database.py          # SQLAlchemy 2.x motoru, oturum yönetimi ve idempotent v2 migrasyonu
│   │   ├── models.py            # Drug, Interaction ve AnalysisHistory ORM modelleri (çift dilli v2 alanlar)
│   │   ├── schemas.py           # Pydantic v2 istek/yanıt ve Türkçe doğrulama şemaları
│   │   ├── seed_data.py         # Idempotent upsert seed yöneticisi (v1 + v2 veri birleştirme)
│   │   ├── seed_drugs_tr.py     # 166 Türkiye piyasa markası / etken madde bilgi tabanı
│   │   ├── seed_interactions_tr.py # 191 çift dilli etkileşim kuralı (halk dili + tıbbi terminoloji)
│   │   ├── main.py              # FastAPI uygulaması, lifespan, CORS ve Türkçe hata yakalayıcılar
│   │   ├── routers/             # analysis, drugs, history, model_info
│   │   └── services/            # interaction_engine, text_parser, ml_model
│   ├── ml/
│   │   ├── train_model.py       # 3.500 vakalı sentetik veri üretimi ve v2.0 model eğitim betiği
│   │   └── artifacts/           # risk_model.pkl ve model_metadata.json
│   └── tests/                   # 63 test (DB/migrasyon, motor/ayrıştırıcı, ML v2 ve REST API/güvenlik/performans)
└── frontend/
    ├── package.json
    ├── index.html
    └── src/
        ├── api/                 # Merkezi Fetch istemcisi ve Türkçe hata dönüştürücü
        ├── components/          # DrugSelector, PatientProfileForm, InteractionCardList,
        │                        # RiskGauge, InteractionNetworkGraph, FeatureImportanceChart,
        │                        # PatientPrintableReport, ClinicianPrintableReport, PrintableReport
        ├── context/             # ThemeContext (Açık/Koyu tema)
        ├── data/                # 14 popüler Türkiye ilacı, 16+ kronik hastalık, organ/besin seçenekleri ve 4 demo senaryo
        ├── hooks/               # useDebounce (250ms)
        ├── pages/               # AnalysisPage, HistoryPage, DrugLibraryPage
        └── utils/               # Çift Türkçe PDF yazdırma/dışa aktarma yardımcısı (pdfExport.js)
```

---

## Kurulum ve Çalıştırma

### Ön Koşullar

- **Python 3.10+** (Windows'ta `python` PATH üzerinde erişilebilir olmalı)
- **Node.js 18+** ve **npm**

### 1. Tek Tıkla Çalıştırma (Windows — Önerilen)

Proje kök dizinindeki **`baslat.bat`** dosyasına çift tıklayın veya komut isteminden çalıştırın:

```bat
baslat.bat
```

`baslat.bat` betiği otomatik olarak şu adımları yürütür:
1. `backend\.venv` sanal ortamını kontrol eder (yoksa oluşturur ve `requirements.txt` paketlerini kurar).
2. `backend\ml\artifacts\risk_model.pkl` ve `model_metadata.json` dosyalarını denetler (eksikse v2.0 modelini otomatik eğitir).
3. `frontend\node_modules` klasörünü denetler (eksikse `npm install` çalıştırır).
4. **FastAPI Backend (`http://localhost:8000`)** ve **React/Vite Frontend (`http://localhost:5173`)** servislerini ayrı komut pencerelerinde başlatır ve erişim adreslerini gösterir.

> **İpucu:** Yalnızca ortam ve bağımlılık doğrulaması yapmak için `baslat.bat --check` komutunu kullanabilirsiniz.

### 2. Manuel Adım Adım Kurulum

#### Ortam Değişkenleri (İsteğe Bağlı)

Varsayılan değerler yerel geliştirme için doğrudan hazırdır. Özelleştirmek isterseniz `.env.example` dosyasını `.env` olarak kopyalayın:

```powershell
Copy-Item .env.example .env
```

#### Backend Kurulumu ve Başlatma

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

# v2.0 ML modeli mevcut değilse yeniden eğitmek için:
.\.venv\Scripts\python.exe -m ml.train_model

# Backend sunucusunu başlat:
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

#### Frontend Kurulumu ve Başlatma (Yeni Terminal)

```powershell
cd frontend
npm install
npm run dev
```

### Erişim Adresleri

- **Web Uygulaması (Frontend):** `http://localhost:5173`
- **Backend API:** `http://localhost:8000`
- **Swagger UI (İnteraktif API Dokümantasyonu):** `http://localhost:8000/docs`
- **Sağlık Kontrolü:** `http://localhost:8000/api/health`

---

## Test, Build ve Başlatıcı Doğrulaması

```powershell
# Backend tüm test paketi (63 test)
cd backend
.\.venv\Scripts\python.exe -m pytest -v

# Frontend production derlemesi
cd ..\frontend
npm run build

# Windows başlatıcı ön koşul doğrulaması
cd ..
cmd /c baslat.bat --check
```

---

## API Uç Noktaları Özeti

| Yöntem | Uç Nokta | Açıklama |
| :---: | :--- | :--- |
| `GET` | `/api/health` | Veritabanı, kayıt sayıları (`166` ilaç, `191` kural) ve bellek içi ML modelinin sağlık durumunu döndürür. |
| `POST` | `/api/analyze` | İlaç listesi ve genişletilmiş v2 hasta profilini (16+ hastalık, 4 kademeli organ, alkol/besin) hibrit motorla analiz eder; çift dilli etkileşimler, risk skoru, grafik ve geçmiş kaydı üretir. |
| `POST` | `/api/parse-text` | Serbest Türkçe reçete metninden Türkiye piyasa markaları ve etken maddeleri doz bilgisiyle birlikte ayıklar. |
| `GET` | `/api/drugs` | 166 ilaçlık kütüphaneyi Türkçe duyarsız arama (`q`), terapötik sınıf (`therapeutic_class`) ve sayfalama ile listeler. |
| `GET` | `/api/drugs/{drug_id}` | Tekil ilaç kaydının çift dilli ayrıntılarını getirir. |
| `POST` | `/api/drugs` | İlaç kütüphanesine yeni ilaç ekler (v1 ve opsiyonel v2 alanlarıyla uyumlu). |
| `PUT` | `/api/drugs/{drug_id}` | Mevcut ilaç kaydını günceller. |
| `DELETE` | `/api/drugs/{drug_id}` | İlaç kaydını veritabanından siler. |
| `GET` | `/api/history` | Geçmiş reçete analizlerini kademeli organ/alkol özetleriyle birlikte tarihe göre azalan sırada listeler. |
| `GET` | `/api/history/{history_id}` | Kaydedilmiş tekil analizin tam anlık görüntüsünü getirir. |
| `DELETE` | `/api/history/{history_id}` | Tekil geçmiş analiz kaydını siler. |
| `GET` | `/api/model-info` | Bellekteki v2.0 ML modelinin algoritmasını, sürümünü, `R²`, `MAE`, `RMSE` metriklerini ve 15 özellik önemini döndürür. |

---

## 4 Hazır Klinik Demo Senaryosu (v2.0) ve Sunum Akışı

Ana analiz ekranının üst bölümünde sunum ve hızlı test için **tek tıkla tüm profili ve Türkiye piyasa ilaçlarını dolduran 4 klinik senaryo** yer alır:

| Senaryo | Hasta Profili | İlaçlar | Beklenen Klinik Bulgu |
| :--- | :--- | :--- | :--- |
| **1. Tansiyon + Greyfurt & Ağrı Kesici Tuzağı** *(Orta Risk)* | 58 yaş, Yüksek Tansiyon, Yüksek Kolesterol, Greyfurt ve Narenciye Suyu | Norvasc, Ator, Majezik | CYP3A4 greyfurt-statin/kalsiyum kanal blokörü etkileşimleri ve NSAİİ tansiyon yükselmesi uyarısı |
| **2. Kan Sulandırıcı + Yeşil Sebze & Mide Hassasiyeti** *(Kritik Risk)* | 67 yaş, Gastrit/Ülser, Kalp Damar/Ritim, Ülser/Kanama Öyküsü, Çarpıntı Eğilimi, K Vitamini Yeşil Sebzeler | Coumadin, Coraspin | Kritik GİS/kanama sinerjisi, mide profiliyle risk yükseltmesi ve K vitamini-Varfarin denge uyarısı |
| **3. Çoklu Kronik İlaç Kullanan Yaşlı Hasta** *(Kritik Risk)* | 74 yaş, Tip 2 Diyabet, Kalp Yetmezliği, Hipertansiyon, Orta-İleri Böbrek Yetmezliği, Hassas Mide, İleri Kalp Yetmezliği, Bitkisel Çaylar | Glifor, Delix, Aldactone, Arveles | Üçlü böbrek tuzağı (ACEi + diüretik + NSAİİ), hiperkalemi, renal Metformin laktik asidoz ve bitkisel etkileşim uyarıları |
| **4. Güvenli Günlük Kullanım** *(Güvenli)* | 34 yaş, normal organ fonksiyonları, ek hastalık/tetikleyici yok | Parol, Pantpas | Bilinen ciddi etkileşim yok, düşük ML risk skoru |

### Önerilen 3 Dakikalık Sunum Akışı

1. **Hızlı Giriş, Tema ve Yasal Uyarı:** Üst bardaki **Açık/Koyu Tema** geçişini, kalıcı Türkçe tıbbi yasal uyarı bandını ve sol paneldeki **Halkın Sık Kullandığı İlaçlar** (tek tıkla ekleme) ile **4 kademeli organ / 16+ kronik hastalık** profilini gösterin.
2. **Kritik Risk Demo Senaryosu & Çift Görünüm:** *"Çoklu Kronik İlaç Kullanan Yaşlı Hasta"* veya *"Kan Sulandırıcı + Yeşil Sebze & Mide Hassasiyeti"* kartına tek tıkla basın. Sonuç kartlarında önce sade **Hasta Özeti** (*Ne Olabilir / Belirtiler / Ne Yapmalısınız*) görünümünü, ardından tek tıkla **Hekim / Tıbbi Detay** (INN etken maddeler, CYP450/hiperkalemi/kanama mekanizması, klinik yönetim) geçişini gösterin.
3. **Etkileşim Ağı ve Açıklanabilir Yapay Zeka (XAI):** **İnteraktif SVG Etkileşim Ağı**'ndaki kırmızı/turuncu bağlantılara tıklayarak etkileşim detayını ve **Recharts** grafiğinde v2.0 modelinin (`3.500` vaka, `R² = 0,9897`, `MAE = 2,50`) vaka bazlı faktör katkılarını sunun.
4. **Serbest Türkçe Reçete Ayrıştırma:** *Reçete Metni* sekmesinde örnek reçeteyi ayrıştırarak (*Coraspin → Aspirin*, *Coumadin → Varfarin*, *Majezik → Flurbiprofen*) piyasa adı ve doz yakalamasını gösterin.
5. **Çift PDF Rapor ve Yönetim Ekranları:** Üst aksiyon çubuğundan hem **Hasta Bilgilendirme Raporu İndir (Sade Dil)** hem de **Hekim / Eczacı Klinik Raporu İndir (Tıbbi Dil)** çıktılarını gösterin; ardından **Geçmiş** ve **İlaç Kütüphanesi** sekmelerini tanıtarak sunumu tamamlayın.
