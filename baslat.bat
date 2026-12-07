@echo off
chcp 65001 >nul
setlocal EnableExtensions

title MediGuard AI - Başlatma Yöneticisi

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"
set "BACKEND_DIR=%ROOT_DIR%\backend"
set "FRONTEND_DIR=%ROOT_DIR%\frontend"
set "VENV_DIR=%BACKEND_DIR%\.venv"
set "VENV_PYTHON=%VENV_DIR%\Scripts\python.exe"
set "MODEL_FILE=%BACKEND_DIR%\ml\artifacts\risk_model.pkl"
set "META_FILE=%BACKEND_DIR%\ml\artifacts\model_metadata.json"

set "CHECK_ONLY=0"
if /I "%~1"=="--check" set "CHECK_ONLY=1"

echo ========================================================================
echo   MediGuard AI - Akıllı İlaç Etkileşimi ve Reçete Risk Analizi Asistanı
echo ========================================================================
echo.

if not exist "%BACKEND_DIR%\app\main.py" (
    echo [HATA] Backend klasörü bulunamadı: "%BACKEND_DIR%"
    echo Lütfen baslat.bat dosyasını proje kök dizininden çalıştırın.
    if "%CHECK_ONLY%"=="0" pause
    exit /b 1
)

if not exist "%FRONTEND_DIR%\package.json" (
    echo [HATA] Frontend klasörü bulunamadı: "%FRONTEND_DIR%"
    echo Lütfen baslat.bat dosyasını proje kök dizininden çalıştırın.
    if "%CHECK_ONLY%"=="0" pause
    exit /b 1
)

echo [1/5] Backend Python sanal ortamı (.venv) kontrol ediliyor...
if not exist "%VENV_PYTHON%" (
    echo [BİLGİ] backend\.venv bulunamadı. Yeni sanal ortam oluşturuluyor...
    where python >nul 2>&1
    if errorlevel 1 (
        echo [HATA] Sistemde Python 3.10+ bulunamadı.
        echo Lütfen Python kurup PATH değişkenine ekleyin: https://www.python.org/downloads/
        if "%CHECK_ONLY%"=="0" pause
        exit /b 1
    )
    python -m venv "%VENV_DIR%"
    if errorlevel 1 (
        echo [HATA] Python sanal ortamı oluşturulamadı.
        if "%CHECK_ONLY%"=="0" pause
        exit /b 1
    )
    echo [TAMAM] Sanal ortam oluşturuldu.
) else (
    echo [TAMAM] Sanal ortam hazır: "%VENV_DIR%"
)

echo.
echo [2/5] Backend Python bağımlılıkları kontrol ediliyor...
"%VENV_PYTHON%" -c "import fastapi, uvicorn, sqlalchemy, sklearn, joblib" >nul 2>&1
if errorlevel 1 (
    echo [BİLGİ] Gerekli Python paketleri yükleniyor ^(requirements.txt^)...
    "%VENV_PYTHON%" -m pip install --upgrade pip >nul 2>&1
    "%VENV_PYTHON%" -m pip install -r "%BACKEND_DIR%\requirements.txt"
    if errorlevel 1 (
        echo [HATA] Backend bağımlılıkları yüklenemedi.
        if "%CHECK_ONLY%"=="0" pause
        exit /b 1
    )
    echo [TAMAM] Backend paketleri yüklendi.
) else (
    echo [TAMAM] Backend paketleri hazır.
)

echo.
echo [3/5] Makine öğrenmesi risk modeli kontrol ediliyor...
if not exist "%MODEL_FILE%" goto :train_model
if not exist "%META_FILE%" goto :train_model
echo [TAMAM] Eğitilmiş ML modeli mevcut: "backend\ml\artifacts\risk_model.pkl"
goto :check_node

:train_model
echo [BİLGİ] ML model dosyaları eksik. Model otomatik olarak eğitiliyor...
pushd "%BACKEND_DIR%"
"%VENV_PYTHON%" -m ml.train_model
set "TRAIN_RC=%ERRORLEVEL%"
popd
if not "%TRAIN_RC%"=="0" (
    echo [HATA] ML model eğitimi başarısız oldu ^(kod: %TRAIN_RC%^).
    if "%CHECK_ONLY%"=="0" pause
    exit /b 1
)
echo [TAMAM] ML risk modeli başarıyla eğitildi.

:check_node
echo.
echo [4/5] Frontend Node.js ve bağımlılıkları kontrol ediliyor...
where node >nul 2>&1
if errorlevel 1 (
    echo [HATA] Sistemde Node.js bulunamadı.
    echo Lütfen Node.js 18+ kurun: https://nodejs.org/
    if "%CHECK_ONLY%"=="0" pause
    exit /b 1
)
where npm >nul 2>&1
if errorlevel 1 (
    echo [HATA] Sistemde npm bulunamadı. Node.js kurulumunuzu kontrol edin.
    if "%CHECK_ONLY%"=="0" pause
    exit /b 1
)

if not exist "%FRONTEND_DIR%\node_modules" (
    echo [BİLGİ] frontend\node_modules bulunamadı. Paketler yükleniyor...
    pushd "%FRONTEND_DIR%"
    call npm install
    set "NPM_RC=%ERRORLEVEL%"
    popd
    if not "%NPM_RC%"=="0" (
        echo [HATA] Frontend bağımlılıkları yüklenemedi ^(kod: %NPM_RC%^).
        if "%CHECK_ONLY%"=="0" pause
        exit /b 1
    )
    echo [TAMAM] Frontend paketleri yüklendi.
) else (
    echo [TAMAM] Frontend paketleri hazır.
)

if "%CHECK_ONLY%"=="1" (
    echo.
    echo [BAŞARILI] Tüm ön koşullar ve kurulum kontrolleri sorunsuz tamamlandı.
    exit /b 0
)

echo.
echo [5/5] Backend ve Frontend servisleri ayrı pencerelerde başlatılıyor...
start "MediGuard AI - Backend API (FastAPI :8000)" /D "%BACKEND_DIR%" cmd /k "chcp 65001 >nul && .venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload"

timeout /t 2 /nobreak >nul

start "MediGuard AI - Frontend Arayüzü (Vite :5173)" /D "%FRONTEND_DIR%" cmd /k "chcp 65001 >nul && npm run dev"

echo.
echo ========================================================================
echo   MediGuard AI servisleri başlatıldı!
echo ========================================================================
echo.
echo   Uygulama Arayüzü (Frontend) : http://localhost:5173
echo   Backend REST API            : http://localhost:8000
echo   API Dokümantasyonu (Swagger): http://localhost:8000/docs
echo   Sistem Sağlık Kontrolü      : http://localhost:8000/api/health
echo.
echo   Tıbbi Yasal Uyarı:
echo   MediGuard AI yalnızca eğitim ve karar destek amaçlı bir yazılım
echo   prototipidir; hekim veya eczacı değerlendirmesinin yerine geçmez.
echo.
echo   Not: Servisleri durdurmak için açılan Backend ve Frontend komut
echo        pencerelerini kapatabilirsiniz.
echo ========================================================================
echo.
pause
exit /b 0
