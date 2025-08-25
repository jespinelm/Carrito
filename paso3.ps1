Write-Host "Creando Page Objects..." -ForegroundColor Yellow

# 1. BasePage.js
$basePage = @'
class BasePage {
  constructor(page) {
    this.page = page;
  }

  async navigateTo(path = '') {
    await this.page.goto('https://opencart.abstracta.us' + path);
    await this.page.waitForLoadState('networkidle');
  }

  async waitForElement(selector, timeout = 10000) {
    await this.page.waitForSelector(selector, { timeout });
  }

  async clickElement(selector) {
    await this.waitForElement(selector);
    await this.page.click(selector);
  }

  async fillField(selector, text) {
    await this.waitForElement(selector);
    await this.page.fill(selector, text);
  }

  async getText(selector) {
    await this.waitForElement(selector);
    return await this.page.textContent(selector);
  }
}

module.exports = BasePage;
'@
$basePage | Out-File -FilePath "pages/BasePage.js" -Encoding UTF8
Write-Host "✅ pages/BasePage.js creado" -ForegroundColor Green

# 2. HomePage.js
$homePage = @'
const BasePage = require('./BasePage');

class HomePage extends BasePage {
  constructor(page) {
    super(page);
    this.myAccountDropdown = 'a[title="My Account"]';
    this.registerLink = 'a:has-text("Register")';
    this.loginLink = 'a:has-text("Login")';
    this.searchInput = 'input[name="search"]';
    this.searchButton = '#search button';
    this.menuLaptops = 'a:has-text("Laptops & Notebooks")';
    this.showAllLaptops = 'a:has-text("Show All Laptops & Notebooks")';
  }

  async goToRegister() {
    await this.clickElement(this.myAccountDropdown);
    await this.clickElement(this.registerLink);
  }

  async goToLogin() {
    await this.clickElement(this.myAccountDropdown);
    await this.clickElement(this.loginLink);
  }

  async searchProduct(productName) {
    await this.fillField(this.searchInput, productName);
    await this.clickElement(this.searchButton);
  }

  async navigateToLaptops() {
    await this.clickElement(this.menuLaptops);
    await this.clickElement(this.showAllLaptops);
  }
}

module.exports = HomePage;
'@
$homePage | Out-File -FilePath "pages/HomePage.js" -Encoding UTF8
Write-Host "✅ pages/HomePage.js creado" -ForegroundColor Green

Write-Host "Page Objects básicos creados!" -ForegroundColor Green
Read-Host "Presiona Enter para continuar"