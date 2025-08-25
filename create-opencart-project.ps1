Write-Host "========================================"
Write-Host "   CREADOR DE PROYECTO OPENCART AUTOMATION"
Write-Host "========================================"
Write-Host ""

# Verificar si Node.js está instalado
try {
    node --version | Out-Null
    Write-Host "✅ Node.js encontrado" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Node.js no está instalado o no está en el PATH." -ForegroundColor Red
    Write-Host "Por favor, instala Node.js desde https://nodejs.org/" -ForegroundColor Red
    Read-Host "Presiona Enter para continuar"
    exit
}

Write-Host ""

# Crear estructura de directorios
Write-Host "Creando estructura de directorios..." -ForegroundColor Yellow
$directories = @(
    "pages",
    "tests", 
    "utils",
    "reports",
    "reports/html-report",
    "reports/json",
    "test-results",
    "screenshots"
)

foreach ($dir in $directories) {
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "✅ Directorio creado: $dir" -ForegroundColor Green
    }
}

Write-Host "✅ Todos los directorios creados" -ForegroundColor Green
Write-Host ""

Write-Host "Creando archivos del proyecto..." -ForegroundColor Yellow
Write-Host ""

# 1. Crear package.json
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

# 2. Crear playwright.config.js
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

# 3. Crear pages/BasePage.js
$basePage = @'
class BasePage {
  constructor(page) {
    this.page = page;
  }

  async navigateTo(path = '') {
    await this.page.goto(`https://opencart.abstracta.us${path}`);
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

# 4. Crear pages/HomePage.js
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

# 5. Crear pages/RegisterPage.js
$registerPage = @'
const BasePage = require('./BasePage');

class RegisterPage extends BasePage {
  constructor(page) {
    super(page);
    this.firstNameInput = '#input-firstname';
    this.lastNameInput = '#input-lastname';
    this.emailInput = '#input-email';
    this.telephoneInput = '#input-telephone';
    this.passwordInput = '#input-password';
    this.confirmPasswordInput = '#input-confirm';
    this.privacyPolicyCheckbox = 'input[name="agree"]';
    this.continueButton = 'input[value="Continue"]';
    this.successMessage = '#content h1';
  }

  async completeRegistration(userData) {
    await this.fillField(this.firstNameInput, userData.firstName);
    await this.fillField(this.lastNameInput, userData.lastName);
    await this.fillField(this.emailInput, userData.email);
    await this.fillField(this.telephoneInput, userData.telephone);
    await this.fillField(this.passwordInput, userData.password);
    await this.fillField(this.confirmPasswordInput, userData.password);
    await this.clickElement(this.privacyPolicyCheckbox);
    await this.clickElement(this.continueButton);
  }

  async getSuccessMessage() {
    return await this.getText(this.successMessage);
  }
}

module.exports = RegisterPage;
'@
$registerPage | Out-File -FilePath "pages/RegisterPage.js" -Encoding UTF8
Write-Host "✅ pages/RegisterPage.js creado" -ForegroundColor Green

# 6. Crear pages/LoginPage.js
$loginPage = @'
const BasePage = require('./BasePage');

class LoginPage extends BasePage {
  constructor(page) {
    super(page);
    this.emailInput = '#input-email';
    this.passwordInput = '#input-password';
    this.loginButton = 'input[value="Login"]';
    this.forgottenPasswordLink = 'a:has-text("Forgotten Password")';
    this.errorMessage = '.alert-danger';
  }

  async login(email, password) {
    await this.fillField(this.emailInput, email);
    await this.fillField(this.passwordInput, password);
    await this.clickElement(this.loginButton);
  }

  async goToForgottenPassword() {
    await this.clickElement(this.forgottenPasswordLink);
  }

  async getErrorMessage() {
    return await this.getText(this.errorMessage);
  }
}

module.exports = LoginPage;
'@
$loginPage | Out-File -FilePath "pages/LoginPage.js" -Encoding UTF8
Write-Host "✅ pages/LoginPage.js creado" -ForegroundColor Green

# 7. Crear pages/ProductsPage.js
$productsPage = @'
const BasePage = require('./BasePage');

class ProductsPage extends BasePage {
  constructor(page) {
    super(page);
    this.productCard = '.product-thumb';
    this.addToCartButton = 'button:has-text("Add to Cart")';
    this.productName = 'h4 a';
    this.successAlert = '.alert-success';
  }

  async addProductToCart(productName) {
    const products = await this.page.$$(this.productCard);
    
    for (const product of products) {
      const name = await product.$eval(this.productName, el => el.textContent.trim());
      if (name.includes(productName)) {
        await product.$(this.addToCartButton).click();
        await this.page.waitForSelector(this.successAlert);
        return true;
      }
    }
    throw new Error(`Product ${productName} not found`);
  }
}

module.exports = ProductsPage;
'@
$productsPage | Out-File -FilePath "pages/ProductsPage.js" -Encoding UTF8
Write-Host "✅ pages/ProductsPage.js creado" -ForegroundColor Green

# 8. Crear pages/ShoppingCartPage.js
$shoppingCartPage = @'
const BasePage = require('./BasePage');

class ShoppingCartPage extends BasePage {
  constructor(page) {
    super(page);
    this.cartButton = '#cart button';
    this.viewCartLink = 'a:has-text("View Cart")';
    this.cartItems = '.table tbody tr';
    this.productName = '.text-left a';
    this.quantityInput = 'input[name*="quantity"]';
    this.updateButton = 'button:has-text("Update")';
    this.removeButton = 'button[data-original-title="Remove"]';
    this.checkoutButton = 'a:has-text("Checkout")';
    this.emptyCartMessage = '#content p:has-text("Your shopping cart is empty!")';
  }

  async goToCart() {
    await this.clickElement(this.cartButton);
    await this.clickElement(this.viewCartLink);
  }

  async getCartItems() {
    return await this.page.$$(this.cartItems);
  }

  async updateProductQuantity(productName, quantity) {
    const items = await this.getCartItems();
    
    for (const item of items) {
      const name = await item.$(this.productName).then(el => el.textContent());
      if (name.includes(productName)) {
        const quantityInput = await item.$(this.quantityInput);
        await quantityInput.fill(quantity.toString());
        await this.clickElement(this.updateButton);
        await this.page.waitForTimeout(1000);
        return;
      }
    }
    throw new Error(`Product ${productName} not found in cart`);
  }

  async removeProduct(productName) {
    const items = await this.getCartItems();
    
    for (const item of items) {
      const name = await item.$(this.productName).then(el => el.textContent());
      if (name.includes(productName)) {
        const removeBtn = await item.$(this.removeButton);
        await removeBtn.click();
        await this.page.waitForTimeout(1000);
        return;
      }
    }
    throw new Error(`Product ${productName} not found in cart`);
  }

  async proceedToCheckout() {
    await this.clickElement(this.checkoutButton);
  }

  async isCartEmpty() {
    return await this.page.$(this.emptyCartMessage) !== null;
  }
}

module.exports = ShoppingCartPage;
'@
$shoppingCartPage | Out-File -FilePath "pages/ShoppingCartPage.js" -Encoding UTF8
Write-Host "✅ pages/ShoppingCartPage.js creado" -ForegroundColor Green

# 9. Crear pages/CheckoutPage.js
$checkoutPage = @'
const BasePage = require('./BasePage');

class CheckoutPage extends BasePage {
  constructor(page) {
    super(page);
    this.firstNameInput = '#input-payment-firstname';
    this.lastNameInput = '#input-payment-lastname';
    this.emailInput = '#input-payment-email';
    this.telephoneInput = '#input-payment-telephone';
    this.addressInput = '#input-payment-address-1';
    this.cityInput = '#input-payment-city';
    this.postCodeInput = '#input-payment-postcode';
    this.countryDropdown = '#input-payment-country';
    this.regionDropdown = '#input-payment-zone';
    this.continueButtons = '#button-account, #button-payment-method, #button-shipping-method, #button-payment-address, #button-shipping-address';
    this.agreeTermsCheckbox = 'input[name="agree"]';
    this.confirmOrderButton = '#button-confirm';
    this.successMessage = '#content h1';
  }

  async fillBillingDetails(details) {
    await this.fillField(this.firstNameInput, details.firstName);
    await this.fillField(this.lastNameInput, details.lastName);
    await this.fillField(this.emailInput, details.email);
    await this.fillField(this.telephoneInput, details.telephone);
    await this.fillField(this.addressInput, details.address);
    await this.fillField(this.cityInput, details.city);
    await this.fillField(this.postCodeInput, details.postCode);
    
    await this.page.selectOption(this.countryDropdown, details.country);
    await this.page.waitForTimeout(500);
    
    await this.page.selectOption(this.regionDropdown, details.region);
  }

  async completeCheckout() {
    const continueButtons = await this.page.$$(this.continueButtons);
    
    for (let i = 0; i < continueButtons.length; i++) {
      if (await continueButtons[i].isVisible()) {
        await continueButtons[i].click();
        await this.page.waitForTimeout(1000);
      }
    }

    await this.clickElement(this.agreeTermsCheckbox);
    await this.clickElement(this.confirmOrderButton);
  }

  async getSuccessMessage() {
    return await this.getText(this.successMessage);
  }
}

module.exports = CheckoutPage;
'@
$checkoutPage | Out-File -FilePath "pages/CheckoutPage.js" -Encoding UTF8
Write-Host "✅ pages/CheckoutPage.js creado" -ForegroundColor Green

# 10. Crear tests/test-data.js
$testData = @'
const testData = {
  user: {
    firstName: "Test",
    lastName: "User",
    email: "testuser" + Math.floor(Math.random() * 10000) + "@example.com",
    telephone: "1234567890",
    password: "Test123!",
    address: "123 Test Street",
    city: "Test City",
    postCode: "12345",
    country: "United States",
    region: "Alabama"
  },
  
  products: {
    macbook: "MacBook Pro",
    samsungTablet: "Samsung Galaxy Tab"
  }
};

module.exports = testData;
'@
$testData | Out-File -FilePath "tests/test-data.js" -Encoding UTF8
Write-Host "✅ tests/test-data.js creado" -ForegroundColor Green

# 11. Crear tests/critical-flows.spec.js
$criticalFlows = @'
const { test, expect } = require("@playwright/test");
const testData = require("./test-data");
const HomePage = require("../pages/HomePage");
const RegisterPage = require("../pages/RegisterPage");
const LoginPage = require("../pages/LoginPage");
const ProductsPage = require("../pages/ProductsPage");
const ShoppingCartPage = require("../pages/ShoppingCartPage");
const CheckoutPage = require("../pages/CheckoutPage");

test.describe("OpenCart Critical Flows", () => {
  let homePage, registerPage, loginPage, productsPage, cartPage, checkoutPage;

  test.beforeEach(async ({ page }) => {
    homePage = new HomePage(page);
    registerPage = new RegisterPage(page);
    loginPage = new LoginPage(page);
    productsPage = new ProductsPage(page);
    cartPage = new ShoppingCartPage(page);
    checkoutPage = new CheckoutPage(page);
    
    await homePage.navigateTo();
  });

  test("Complete critical user journey", async ({ page }) => {
    // 1. Registro de usuario
    await test.step("Complete user registration", async () => {
      await homePage.goToRegister();
      await registerPage.completeRegistration(testData.user);
      const successMessage = await registerPage.getSuccessMessage();
      expect(successMessage).toContain("Your Account Has Been Created!");
    });

    // 2. Validar inicio de sesión
    await test.step("Validate login functionality", async () => {
      await homePage.goToLogin();
      await loginPage.login(testData.user.email, testData.user.password);
      await expect(page).toHaveURL(/.*route=account\/account/);
    });

    // 3. Navegar a Laptops
    await test.step("Navigate to Laptops section", async () => {
      await homePage.navigateToLaptops();
      await expect(page).toHaveURL(/.*path=18/);
    });

    // 4. Agregar MacBook Pro al carrito
    await test.step("Add MacBook Pro to cart", async () => {
      await productsPage.addProductToCart(testData.products.macbook);
      const alertText = await productsPage.getText(productsPage.successAlert);
      expect(alertText).toContain("Success: You have added");
    });

    // 5. Buscar y agregar Samsung Galaxy Tablet
    await test.step("Search and add Samsung Galaxy Tablet", async () => {
      await homePage.searchProduct(testData.products.samsungTablet);
      await productsPage.addProductToCart(testData.products.samsungTablet);
      const alertText = await productsPage.getText(productsPage.successAlert);
      expect(alertText).toContain("Success: You have added");
    });

    // 6. Ir al carrito y eliminar MacBook Pro
    await test.step("Remove MacBook Pro from cart", async () => {
      await cartPage.goToCart();
      await cartPage.removeProduct(testData.products.macbook);
      const items = await cartPage.getCartItems();
      expect(items.length).toBe(1);
    });

    // 7. Agregar otra unidad de Samsung Galaxy Tablet
    await test.step("Add another Samsung Galaxy Tablet unit", async () => {
      await cartPage.updateProductQuantity(testData.products.samsungTablet, 2);
      const quantityInput = await page.$eval(cartPage.quantityInput, el => el.value);
      expect(quantityInput).toBe("2");
    });

    // 8. Completar proceso de compra
    await test.step("Complete checkout process", async () => {
      await cartPage.proceedToCheckout();
      await checkoutPage.fillBillingDetails(testData.user);
      await checkoutPage.completeCheckout();
      
      const successMessage = await checkoutPage.getSuccessMessage();
      expect(successMessage).toContain("Your order has been placed!");
    });
  });

  test("Test password reset functionality", async ({ page }) => {
    await test.step("Test password reset", async () => {
      await homePage.goToLogin();
      await loginPage.goToForgottenPassword();
      
      await loginPage.fillField(loginPage.emailInput, testData.user.email);
      await loginPage.clickElement("input[value='Continue']");
      
      const successMessage = await loginPage.getText(".alert-success");
      expect(successMessage).toContain("An email with a confirmation link");
    });
  });
});
'@
$criticalFlows | Out-File -FilePath "tests/critical-flows.spec.js" -Encoding UTF8
Write-Host "✅ tests/critical-flows.spec.js creado" -ForegroundColor Green

# 12. Crear utils/helpers.js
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

# 13. Crear README.md
$readme = @'
# OpenCart Automation Project

## Prerequisites
- Node.js 16+
- npm

## Installation
```bash
npm install
npx playwright install