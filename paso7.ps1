Write-Host "Creando archivos finales..." -ForegroundColor Yellow

# 1. helpers.js
$helpers = @'
class Helpers {
  static generateRandomEmail() {
    return "test" + Math.random().toString(36).substring(2, 10) + "@example.com";
  }

  static async takeScreenshot(page, name) {
    await page.screenshot({ path: "screenshots/" + name + "-" + Date.now() + ".png" });
  }

  static async waitForNavigation(page) {
    await page.waitForNavigation({ waitUntil: "networkidle" });
  }
}

module.exports = Helpers;
'@
$helpers | Out-File -FilePath "utils/helpers.js" -Encoding UTF8
Write-Host "✅ utils/helpers.js creado" -ForegroundColor Green

# 2. README.md
$readme = @'
# OpenCart Automation Project

## Prerequisites
- Node.js 16+
- npm

## Installation
```bash
npm install
npx playwright install