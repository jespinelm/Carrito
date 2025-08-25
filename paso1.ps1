Write-Host "Creando estructura de carpetas..." -ForegroundColor Yellow

# Crear carpetas principales
$carpetas = @("pages", "tests", "utils", "reports", "test-results", "screenshots")
foreach ($carpeta in $carpetas) {
    if (!(Test-Path $carpeta)) {
        New-Item -ItemType Directory -Name $carpeta -Force
        Write-Host "✅ Carpeta creada: $carpeta" -ForegroundColor Green
    }
}

# Crear subcarpetas de reports
$subcarpetas = @("reports/html-report", "reports/json")
foreach ($subcarpeta in $subcarpetas) {
    if (!(Test-Path $subcarpeta)) {
        New-Item -ItemType Directory -Name $subcarpeta -Force
        Write-Host "✅ Subcarpeta creada: $subcarpeta" -ForegroundColor Green
    }
}

Write-Host "Estructura de carpetas completada!" -ForegroundColor Green
Read-Host "Presiona Enter para continuar"