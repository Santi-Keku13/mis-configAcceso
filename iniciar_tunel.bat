@echo off
echo Iniciando tunel de Cloudflare...

:: 1. Limpiar el log anterior
if exist tunnel.log del tunnel.log

:: 2. Iniciar cloudflared
start /b cloudflared tunnel --url http://localhost:3002 > tunnel.log 2>&1

echo Esperando 10 segundos...
timeout /t 10 /nobreak > nul

:: 3. Extraer la URL
for /f "tokens=*" %%i in ('powershell -Command "Select-String -Path 'tunnel.log' -Pattern 'https://[a-z0-9-]+\.trycloudflare\.com' | ForEach-Object { $_.Matches.Value } | Select-Object -First 1"') do set NUEVA_URL=%%i

if "%NUEVA_URL%"=="" (
    echo [ERROR] No se detecto la URL. Revisa si cloudflared se esta ejecutando bien.
    pause
    exit /b
)

echo URL detectada: %NUEVA_URL%

:: 4. Crear el archivo JSON DENTRO de la carpeta public
echo {"API_BASE_URL": "%NUEVA_URL%"} > public\config.json

echo Subiendo a Netlify...
:: Apuntamos el deploy directamente a la carpeta public para evitar errores de Hugo
call netlify deploy --dir=public --prod -m "Actualizacion de URL de Tunel"

echo.
echo ¡Hecho! Tu APK ya tiene la nueva direccion en:
echo https://config-verificador-accesosur.netlify.app/config.json
echo.
pause