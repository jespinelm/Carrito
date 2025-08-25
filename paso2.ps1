Write-Host "Creando archivos de configuración..." -ForegroundColor Yellow

# 1. package.json
$packageJson = @'
{
  "name": "opencart-automation",
  "version": "1.0.0",
  "description": "Automatización de pruebas para OpenCart",
  "scripts": {
    "test": "npx playwright test",
    "test:headed": "npx playwright test --headed",
    "test:report": "npx playwright test --reporter=html",
    "show-report": "npx playwright show-report"
  },
  "devDependencies": {
    "@playwright/test": "^1.40.0"
  }
}
'@
$packageJson | Out-File -FilePath "package.json" -Encoding UTF8
Write-Host "✅ package.json creado" -ForegroundColor Green

# 2. playwright.config.js
$playwrightConfig = @'
const { defineConfig, devices } = require('@playwright/test');

module.exports = defineConfig({
  testDir: './tests',
  timeout: 60000,
  retries: 1,
  workers: 1,
  reporter: [
    ['html', { outputFolder: 'reports/html-report', open: 'never' }],
    ['json', { outputFolder: 'reports/json', outputFile: 'test-results.json' }]
  ],
  use: {
    baseURL: 'https://opencart.abstracta.us',
    headless: false,
    viewport: { width: 1280, height: 720 },
    ignoreHTTPSErrors: true,
    video: 'on-first-retry',
    screenshot: 'on',
    trace: 'on-first-retry',
  },
  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
    },
  ],
});
'@
$playwrightConfig | Out-File -FilePath "playwright.config.js" -Encoding UTF8
Write-Host "✅ playwright.config.js creado" -ForegroundColor Green

Write-Host "Archivos de configuración creados!" -ForegroundColor Green
Read-Host "Presiona Enter para continuar"