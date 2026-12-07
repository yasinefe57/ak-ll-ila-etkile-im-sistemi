# MediGuard AI — Yapay Zeka Geliştirme Kuralları (`AI_RULES.md`)

Bu belge, **MediGuard AI: Akıllı İlaç Etkileşimi ve Reçete Risk Analizi Asistanı** projesinin tüm fazlarında uyulması zorunlu teknik, güvenlik, performans, kullanıcı deneyimi ve token tasarrufu kurallarını tanımlar. Tüm dokümantasyon, arayüz metinleri, hata mesajları ve rapor çıktıları **tamamen Türkçe** olmalıdır.

---

## 1. Token-Dostu Çalışma Protokolü

1. **Kapsamlı Bağlam Sınırı:** Her oturumda yalnızca kullanıcı tarafından belirtilen tek bir `docs/fazlar/faz-X.md` dosyasını ve bu `AI_RULES.md` dosyasını oku.
2. **Gereksiz Tarama Yasağı:** Proje dizininin tamamını veya mevcut faz ile ilgisi olmayan dosyaları tarama; yalnızca ilgili faz dosyasındaki **"İlgili Dosyalar"** listesine odaklan.
3. **Küçük ve Modüler Dosyalar:** Tek sorumluluk ilkesini (SRP) uygula. Aşırı büyüyen monolitik dosyalar yazma; servisleri, şemaları, router'ları ve React bileşenlerini küçük, okunabilir ve kolay test edilebilir parçalara böl.
4. **Adım Adım İlerleme ve Onay:** Bir görev tamamlandığında yalnızca ilgili faz dosyasındaki `- [ ]` kutucuğunu `- [x]` olarak güncelle. Faz bittiğinde kısa bir özet ile önerilen Git commit mesajını paylaş ve **kullanıcı açıkça onaylamadan** bir sonraki faza geçme.

---

## 2. Güvenlik Standartları

1. **Sıkı Girdi Doğrulaması:** Tüm FastAPI istek gövdelerini, sorgu parametrelerini ve yol parametrelerini **Pydantic v2** ile doğrula (veri tipi, minimum/maksimum uzunluk, sayısal aralıklar ve izin verilen enum/kategori değerleri).
2. **SQL Enjeksiyon Koruması:** Ham SQL metin birleştirmesi (`f"SELECT ... {param}"`) kesinlikle yasaktır. Tüm veritabanı işlemleri yalnızca **SQLAlchemy 2.x ORM** ve parametreli sorgular üzerinden yapılmalıdır.
3. **Sıkı CORS Politikası:** CORS ayarlarını açık uçlu (`allow_origins=["*"]`) bırakma. Yalnızca izin verilen geliştirme frontend adresine (`http://localhost:5173`, ortam değişkeninden okunarak) izin ver.
4. **Güvenli Hata Yönetimi:** API hatalarında sunucu iç yapısını, dosya yollarını veya Python stack-trace bilgisini istemciye sızdırma. Global hata yakalayıcılar ile kullanıcıya anlamlı, standart ve güvenli **Türkçe hata mesajları** döndür; teknik ayrıntıları yalnızca sunucu günlüğüne kaydet.
5. **XSS Koruması:** Frontend tarafında `dangerouslySetInnerHTML`, `innerHTML` veya doğrulanmamış HTML enjeksiyonu kesinlikle kullanma. React'ın varsayılan güvenli metin işleme mekanizmasına bağlı kal.
6. **Gizli Bilgi ve Ortam Değişkeni Yönetimi:** Tüm yapılandırma değerlerini ve olası gizli anahtarları ortam değişkenlerinden oku. Örnek şablonu `.env.example` dosyasında paylaş; gerçek `.env` dosyasını mutlaka `.gitignore` içine ekle ve asla depoya gönderme.
7. **Kalıcı Tıbbi Yasal Uyarı:** Arayüzün her zaman görünür bir alanında, sistemin yalnızca bir **karar destek prototipi** olduğunu ve **hekim/eczacı tavsiyesi yerine geçmediğini** net biçimde belirten Türkçe yasal uyarı bulundur.

---

## 3. Performans ve Hız

1. **Model Önbellekleme (Singleton / Cache):** Eğitilmiş Scikit-Learn modelini (`.pkl`) ve meta verilerini her API isteğinde diskten okuma. FastAPI `lifespan` yaşam döngüsü ile uygulama açılışında belleğe **tek seferde** yükle ve tüm isteklerde bellek içi örnek üzerinden çıkarım yap.
2. **Veritabanı İndeksleme:** SQLite tablolarında sık sorgulanan ve filtrelenen sütunlara (ilaç adı, etken madde, etkileşim çiftleri, etkileşim türü, analiz tarihi) SQLAlchemy üzerinde açık **indeks (`index=True` veya bileşik `Index`)** tanımla.
3. **Frontend Arama ve Render Optimizasyonu:** İlaç arama kutularında mutlaka **debounce** (varsayılan `250ms`) uygula. Gereksiz API isteklerini ve bileşen yeniden çizimlerini (re-render) önlemek için uygun yerlerde `useMemo` ve `useCallback` kullan.
4. **Hafif Bağımlılıklar:** Ağır ve gereksiz üçüncü parti kütüphaneler eklemekten kaçın; grafik ve etkileşim ağı gibi bileşenlerde hafif, hızlı yüklenen çözümleri (SVG, Recharts, Lucide-React) tercih et.

---

## 4. UX ve Front-End Tasarım Kalitesi

1. **MedTech / HealthTech Tasarım Dili:** Güven veren, temiz, modern ve klinik okunabilirliği yüksek bir arayüz tasarla. **Açık/Koyu tema desteği**, yüksek renk kontrastı, düzenli tipografi ve mobil/tablet/masaüstü uyumlu (responsive) yerleşim sağla.
2. **Eksiksiz Arayüz Durumları:** Veri çeken veya işlem yürüten her ekranda ve bileşende şu 3 durumu eksiksiz tasarla:
   - **Yükleniyor (Loading):** Skeleton veya zarif Spinner göstergesi.
   - **Boş Durum (Empty State):** Kullanıcıyı yönlendiren açıklayıcı Türkçe mesaj ve aksiyon önerisi.
   - **Hata Durumu (Error State):** Anlaşılır Türkçe hata kartı ve "Tekrar Dene" seçeneği.
3. **Hazır Klinik Demo Senaryoları:** Sunum ve hızlı test kolaylığı için ana analiz ekranında tek tıkla formu dolduran gerçekçi klinik demo senaryoları (v1.0'da 3, v2.0'da 4 kapsamlı senaryo) bulundur:
   - **Yüksek / Kritik Risk Senaryoları** (ör. tansiyon + greyfurt & ağrı kesici tuzağı, kan sulandırıcı + yeşil sebze & mide hassasiyeti, çoklu kronik ilaç kullanan yaşlı hasta)
   - **Güvenli Günlük Kullanım Senaryosu** (bilinen ciddi etkileşimi olmayan düşük riskli kombinasyon)
4. **Tam Türkçe Deneyim:** Menü adları, butonlar, form etiketleri, doğrulama uyarıları, şiddet rozetleri, grafik eksenleri ve PDF rapor başlıkları eksiksiz ve akıcı Türkçe olmalıdır.

---

## 5. Çift Dilli İletişim ve Veri Genişletme Standartları (v2.0)

1. **Çift Dilli İletişim Standardı (Halk Dili vs. Tıbbi Terminoloji):**
   - **Hasta / Halk Görünümü:** Ana arayüzde ve vatandaş raporunda teknik/Latince terimler kullanma. Her etkileşimi sade, anlaşılır günlük Türkçe ile açıkla (*"Bu iki ilaç birlikte alındığında mide duvarını tahriş edebilir"* gibi), dikkat edilmesi gereken belirtileri (*"Midede yanma, baş dönmesi, olağandışı morarma"*) ve pratik kullanım ipuçlarını (*"İki ilacın arasına en az 4 saat koyun"*) net ve eyleme dönük biçimde yaz.
   - **Hekim / Eczacı Görünümü:** Doktor raporunda ve "Hekim / Tıbbi Detay" sekmesinde profesyonel farmakolojik terminoloji kullan: etken madde INN adları, CYP450 enzim inhibisyonu/indüksiyonu, farmakodinamik sinerji, QT uzaması, hiperkalemi, GİS kanama riski, INR/eGFR/elektrolit izlem önerileri gibi klinik standart ifadeler sun.
2. **Veri Genişletme ve Migrasyon Güvenliği:**
   - Veritabanı şeması genişletilirken mevcut SQLite veritabanı (`mediguard.db`) ile asla çakışma yaşanmamalıdır.
   - Uygulama başlangıcında (`init_db` / migrasyon yardımcısı) mevcut tablolar incelenmeli, eksik sütunlar veya yeni indeksler veri kaybı olmadan (`ALTER TABLE ... ADD COLUMN` vb. denetimli ve güvenli şema kontrolleriyle) idempotent biçimde eklenmelidir.
   - Yeni seed verisi (`seed_data.py`) mevcut kayıtları zenginleştirirken (`upsert` / güvenli güncelleme) kullanıcının sonradan eklediği özel ilaçları ve geçmiş analiz kayıtlarını (`analysis_history`) silmemeli, bozmamalıdır.
   - API sözleşmeleri mümkün olduğunca geriye dönük uyumlu (eski alanlar korunarak yeni alanlar eklenerek) genişletilmelidir.

---

## 6. Git ve Kod Kalitesi

1. **Conventional Commit Standardı:** Her faz tamamlandığında o faza özel, açıklayıcı ve tutarlı bir Türkçe/Conventional Git commit mesajı öner.
   - Örnek: `feat(faz-1): SQLite veritabani semasi ve ilac veri seti eklendi`
   - Örnek: `feat(faz-4): guvenli FastAPI uc noktalari ve lifespan model onbellegi eklendi`
2. **Temiz Kod ve Tip Güvenliği:** Python tarafında fonksiyon imzalarında açık tip belirtimleri (type hints), Frontend tarafında tutarlı bileşen klasörlemesi ve anlamlı değişken/bileşen adları kullan.
3. **Regresyon Kontrolü:** Her fazın sonunda ilgili faz dosyasındaki **"Tamamlanma Kriteri (Definition of Done)"** maddelerini somut test veya komutlarla doğrulamadan fazı tamamlandı olarak işaretleme.
