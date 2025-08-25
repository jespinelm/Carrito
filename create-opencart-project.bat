@echo off
chcp 65001 > nul
echo.
echo ========================================
echo    CREADOR DE PROYECTO OPENCART AUTOMATION
echo ========================================
echo.

REM Verificar si Node.js está instalado
node --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js no está instalado o no está en el PATH.
    echo Por favor, instala Node.js desde https://nodejs.org/
    pause
    exit /b 1
)

echo ✅ Node.js encontrado
echo.

REM Crear estructura de directorios
echo Creando estructura de directorios...
if not exist pages mkdir pages
if not exist tests mkdir tests
if not exist utils mkdir utils
if not exist reports mkdir reports
if not exist reports\html-report mkdir reports\html-report
if not exist reports\json mkdir reports\json
if not exist test-results mkdir test-results
if not exist screenshots mkdir screenshots

echo ✅ Directorios creados
echo.

echo Creando archivos del proyecto...
echo.

REM Crear package.json
echo Creando package.json...
(
echo {
echo   "name": "opencart-automation",
echo   "version": "1.0.0",
echo   "description": "Automatización de pruebas para OpenCart",
echo   "scripts": {
echo     "test": "npx playwright test",
echo     "test:headed": "npx playwright test --headed",
echo     "test:report": "npx playwright test --reporter=html",
echo     "show-report": "npx playwright show-report"
echo   },
echo   "devDependencies": {
echo     "@playwright/test": "^1.40.0"
echo   }
echo }
) > package.json
echo ✅ package.json creado

REM Crear playwright.config.js
echo Creando playwright.config.js...
(
echo const { defineConfig, devices } = require('@playwright/test');
echo.
echo module.exports = defineConfig({
echo   testDir: './tests',
echo   timeout: 60000,
echo   retries: 1,
echo   workers: 1,
echo   reporter: [
echo     ['html', { outputFolder: 'reports/html-report', open: 'never' }],
echo     ['json', { outputFolder: 'reports/json', outputFile: 'test-results.json' }]
echo   ],
echo   use: {
echo     baseURL: 'https://opencart.abstracta.us',
echo     headless: false,
echo     viewport: { width: 1280, height: 720 },
echo     ignoreHTTPSErrors: true,
echo     video: 'on-first-retry',
echo     screenshot: 'on',
echo     trace: 'on-first-retry',
echo   },
echo   projects: [
echo     {
echo       name: 'chromium',
echo       use: { ...devices['Desktop Chrome'] },
echo     },
echo   ],
echo });
) > playwright.config.js
echo ✅ playwright.config.js creado

REM Crear pages/BasePage.js
echo Creando pages/BasePage.js...
(
echo class BasePage {
echo   constructor(page) {
echo     this.page = page;
echo   }
echo.
echo   async navigateTo(path) {
echo     await this.page.goto('https://opencart.abstracta.us' + path);
echo     await this.page.waitForLoadState('networkidle');
echo   }
echo.
echo   async waitForElement(selector, timeout) {
echo     await this.page.waitForSelector(selector, { timeout });
echo   }
echo.
echo   async clickElement(selector) {
echo     await this.waitForElement(selector, 10000);
echo     await this.page.click(selector);
echo   }
echo.
echo   async fillField(selector, text) {
echo     await this.waitForElement(selector, 10000);
echo     await this.page.fill(selector, text);
echo   }
echo.
echo   async getText(selector) {
echo     await this.waitForElement(selector, 10000);
echo     return await this.page.textContent(selector);
echo   }
echo }
echo.
echo module.exports = BasePage;
) > pages\BasePage.js
echo ✅ pages/BasePage.js creado

REM Crear pages/HomePage.js
echo Creando pages/HomePage.js...
(
echo const BasePage = require('./BasePage');
echo.
echo class HomePage extends BasePage {
echo   constructor(page) {
echo     super(page);
echo     this.myAccountDropdown = 'a[title="My Account"]';
echo     this.registerLink = 'a:has-text("Register")';
echo     this.loginLink = 'a:has-text("Login")';
echo     this.searchInput = 'input[name="search"]';
echo     this.searchButton = '#search button';
echo     this.menuLaptops = 'a:has-text("Laptops & Notebooks")';
echo     this.showAllLaptops = 'a:has-text("Show All Laptops & Notebooks")';
echo   }
echo.
echo   async goToRegister() {
echo     await this.clickElement(this.myAccountDropdown);
echo     await this.clickElement(this.registerLink);
echo   }
echo.
echo   async goToLogin() {
echo     await this.clickElement(this.myAccountDropdown);
echo     await this.clickElement(this.loginLink);
echo   }
echo.
echo   async searchProduct(productName) {
echo     await this.fillField(this.searchInput, productName);
echo     await this.clickElement(this.searchButton);
echo   }
echo.
echo   async navigateToLaptops() {
echo     await this.clickElement(this.menuLaptops);
echo     await this.clickElement(this.showAllLaptops);
echo   }
echo }
echo.
echo module.exports = HomePage;
) > pages\HomePage.js
echo ✅ pages/HomePage.js creado

REM Crear pages/RegisterPage.js
echo Creando pages/RegisterPage.js...
(
echo const BasePage = require('./BasePage');
echo.
echo class RegisterPage extends BasePage {
echo   constructor(page) {
echo     super(page);
echo     this.firstNameInput = '#input-firstname';
echo     this.lastNameInput = '#input-lastname';
echo     this.emailInput = '#input-email';
echo     this.telephoneInput = '#input-telephone';
echo     this.passwordInput = '#input-password';
echo     this.confirmPasswordInput = '#input-confirm';
echo     this.privacyPolicyCheckbox = 'input[name="agree"]';
echo     this.continueButton = 'input[value="Continue"]';
echo     this.successMessage = '#content h1';
echo   }
echo.
echo   async completeRegistration(userData) {
echo     await this.fillField(this.firstNameInput, userData.firstName);
echo     await this.fillField(this.lastNameInput, userData.lastName);
echo     await this.fillField(this.emailInput, userData.email);
echo     await this.fillField(this.telephoneInput, userData.telephone);
echo     await this.fillField(this.passwordInput, userData.password);
echo     await this.fillField(this.confirmPasswordInput, userData.password);
echo     await this.clickElement(this.privacyPolicyCheckbox);
echo     await this.clickElement(this.continueButton);
echo   }
echo.
echo   async getSuccessMessage() {
echo     return await this.getText(this.successMessage);
echo   }
echo }
echo.
echo module.exports = RegisterPage;
) > pages\RegisterPage.js
echo ✅ pages/RegisterPage.js creado

REM Crear pages/LoginPage.js
echo Creando pages/LoginPage.js...
(
echo const BasePage = require('./BasePage');
echo.
echo class LoginPage extends BasePage {
echo   constructor(page) {
echo     super(page);
echo     this.emailInput = '#input-email';
echo     this.passwordInput = '#input-password';
echo     this.loginButton = 'input[value="Login"]';
echo     this.forgottenPasswordLink = 'a:has-text("Forgotten Password")';
echo     this.errorMessage = '.alert-danger';
echo   }
echo.
echo   async login(email, password) {
echo     await this.fillField(this.emailInput, email);
echo     await this.fillField(this.passwordInput, password);
echo     await this.clickElement(this.loginButton);
echo   }
echo.
echo   async goToForgottenPassword() {
echo     await this.clickElement(this.forgottenPasswordLink);
echo   }
echo.
echo   async getErrorMessage() {
echo     return await this.getText(this.errorMessage);
echo   }
echo }
echo.
echo module.exports = LoginPage;
) > pages\LoginPage.js
echo ✅ pages/LoginPage.js creado

REM Crear pages/ProductsPage.js
echo Creando pages/ProductsPage.js...
(
echo const BasePage = require('./BasePage');
echo.
echo class ProductsPage extends BasePage {
echo   constructor(page) {
echo     super(page);
echo     this.productCard = '.product-thumb';
echo     this.addToCartButton = 'button:has-text("Add to Cart")';
echo     this.productName = 'h4 a';
echo     this.successAlert = '.alert-success';
echo   }
echo.
echo   async addProductToCart(productName) {
echo     const products = await this.page.$$(this.productCard);
echo.
echo     for (const product of products) {
echo       const name = await product.$eval(this.productName, el => el.textContent.trim());
echo       if (name.includes(productName)) {
echo         await product.$(this.addToCartButton).click();
echo         await this.page.waitForSelector(this.successAlert);
echo         return true;
echo       }
echo     }
echo     throw new Error('Product ' + productName + ' not found');
echo   }
echo }
echo.
echo module.exports = ProductsPage;
) > pages\ProductsPage.js
echo ✅ pages/ProductsPage.js creado

REM Crear pages/ShoppingCartPage.js
echo Creando pages/ShoppingCartPage.js...
(
echo const BasePage = require('./BasePage');
echo.
echo class ShoppingCartPage extends BasePage {
echo   constructor(page) {
echo     super(page);
echo     this.cartButton = '#cart button';
echo     this.viewCartLink = 'a:has-text("View Cart")';
echo     this.cartItems = '.table tbody tr';
echo     this.productName = '.text-left a';
echo     this.quantityInput = 'input[name*="quantity"]';
echo     this.updateButton = 'button:has-text("Update")';
echo     this.removeButton = 'button[data-original-title="Remove"]';
echo     this.checkoutButton = 'a:has-text("Checkout")';
echo     this.emptyCartMessage = '#content p:has-text("Your shopping cart is empty!")';
echo   }
echo.
echo   async goToCart() {
echo     await this.clickElement(this.cartButton);
echo     await this.clickElement(this.viewCartLink);
echo   }
echo.
echo   async getCartItems() {
echo     return await this.page.$$(this.cartItems);
echo   }
echo.
echo   async updateProductQuantity(productName, quantity) {
echo     const items = await this.getCartItems();
echo.
echo     for (const item of items) {
echo       const name = await item.$(this.productName).then(el => el.textContent());
echo       if (name.includes(productName)) {
echo         const quantityInput = await item.$(this.quantityInput);
echo         await quantityInput.fill(quantity.toString());
echo         await this.clickElement(this.updateButton);
echo         await this.page.waitForTimeout(1000);
echo         return;
echo       }
echo     }
echo     throw new Error('Product ' + productName + ' not found in cart');
echo   }
echo.
echo   async removeProduct(productName) {
echo     const items = await this.getCartItems();
echo.
echo     for (const item of items) {
echo       const name = await item.$(this.productName).then(el => el.textContent());
echo       if (name.includes(productName)) {
echo         const removeBtn = await item.$(this.removeButton);
echo         await removeBtn.click();
echo         await this.page.waitForTimeout(1000);
echo         return;
echo       }
echo     }
echo     throw new Error('Product ' + productName + ' not found in cart');
echo   }
echo.
echo   async proceedToCheckout() {
echo     await this.clickElement(this.checkoutButton);
echo   }
echo.
echo   async isCartEmpty() {
echo     return await this.page.$(this.emptyCartMessage) !== null;
echo   }
echo }
echo.
echo module.exports = ShoppingCartPage;
) > pages\ShoppingCartPage.js
echo ✅ pages/ShoppingCartPage.js creado

REM Crear pages/CheckoutPage.js
echo Creando pages/CheckoutPage.js...
(
echo const BasePage = require('./BasePage');
echo.
echo class CheckoutPage extends BasePage {
echo   constructor(page) {
echo     super(page);
echo     this.firstNameInput = '#input-payment-firstname';
echo     this.lastNameInput = '#input-payment-lastname';
echo     this.emailInput = '#input-payment-email';
echo     this.telephoneInput = '#input-payment-telephone';
echo     this.addressInput = '#input-payment-address-1';
echo     this.cityInput = '#input-payment-city';
echo     this.postCodeInput = '#input-payment-postcode';
echo     this.countryDropdown = '#input-payment-country';
echo     this.regionDropdown = '#input-payment-zone';
echo     this.continueButtons = '#button-account, #button-payment-method, #button-shipping-method, #button-payment-address, #button-shipping-address';
echo     this.agreeTermsCheckbox = 'input[name="agree"]';
echo     this.confirmOrderButton = '#button-confirm';
echo     this.successMessage = '#content h1';
echo   }
echo.
echo   async fillBillingDetails(details) {
echo     await this.fillField(this.firstNameInput, details.firstName);
echo     await this.fillField(this.lastNameInput, details.lastName);
echo     await this.fillField(this.emailInput, details.email);
echo     await this.fillField(this.telephoneInput, details.telephone);
echo     await this.fillField(this.addressInput, details.address);
echo     await this.fillField(this.cityInput, details.city);
echo     await this.fillField(this.postCodeInput, details.postCode);
echo.
echo     await this.page.selectOption(this.countryDropdown, details.country);
echo     await this.page.waitForTimeout(500);
echo.
echo     await this.page.selectOption(this.regionDropdown, details.region);
echo   }
echo.
echo   async completeCheckout() {
echo     const continueButtons = await this.page.$$(this.continueButtons);
echo.
echo     for (let i = 0; i < continueButtons.length; i++) {
echo       if (await continueButtons[i].isVisible()) {
echo         await continueButtons[i].click();
echo         await this.page.waitForTimeout(1000);
echo       }
echo     }
echo.
echo     await this.clickElement(this.agreeTermsCheckbox);
echo     await this.clickElement(this.confirmOrderButton);
echo   }
echo.
echo   async getSuccessMessage() {
echo     return await this.getText(this.successMessage);
echo   }
echo }
echo.
echo module.exports = CheckoutPage;
) > pages\CheckoutPage.js
echo ✅ pages/CheckoutPage.js creado

REM Crear tests/test-data.js
echo Creando tests/test-data.js...
(
echo const testData = {
echo   user: {
echo     firstName: 'Test',
echo     lastName: 'User',
echo     email: 'testuser' + Math.floor(Math.random() * 10000) + '@example.com',
echo     telephone: '1234567890',
echo     password: 'Test123!',
echo     address: '123 Test Street',
echo     city: 'Test City',
echo     postCode: '12345',
echo     country: 'United States',
echo     region: 'Alabama'
echo   },
echo.
echo   products: {
echo     macbook: 'MacBook Pro',
echo     samsungTablet: 'Samsung Galaxy Tab'
echo   }
echo };
echo.
echo module.exports = testData;
) > tests\test-data.js
echo ✅ tests/test-data.js creado

REM Crear tests/critical-flows.spec.js
echo Creando tests/critical-flows.spec.js...
(
echo const { test, expect } = require('@playwright/test');
echo const testData = require('./test-data');
echo const HomePage = require('../pages/HomePage');
echo const RegisterPage = require('../pages/RegisterPage');
echo const LoginPage = require('../pages/LoginPage');
echo const ProductsPage = require('../pages/ProductsPage');
echo const ShoppingCartPage = require('../pages/ShoppingCartPage');
echo const CheckoutPage = require('../pages/CheckoutPage');
echo.
echo test.describe('OpenCart Critical Flows', () => {
echo   let homePage, registerPage, loginPage, productsPage, cartPage, checkoutPage;
echo.
echo   test.beforeEach(async ({ page }) => {
echo     homePage = new HomePage(page);
echo     registerPage = new RegisterPage(page);
echo     loginPage = new LoginPage(page);
echo     productsPage = new ProductsPage(page);
echo     cartPage = new ShoppingCartPage(page);
echo     checkoutPage = new CheckoutPage(page);
echo.
echo     await homePage.navigateTo();
echo   });
echo.
echo   test('Complete critical user journey', async ({ page }) => {
echo     // 1. Registro de usuario
echo     await test.step('Complete user registration', async () => {
echo       await homePage.goToRegister();
echo       await registerPage.completeRegistration(testData.user);
echo       const successMessage = await registerPage.getSuccessMessage();
echo       expect(successMessage).toContain('Your Account Has Been Created!');
echo     });
echo.
echo     // 2. Validar inicio de sesión
echo     await test.step('Validate login functionality', async () => {
echo       await homePage.goToLogin();
echo       await loginPage.login(testData.user.email, testData.user.password);
echo       await expect(page).toHaveURL(/.*route=account\\/account/);
echo     });
echo.
echo     // 3. Navegar a Laptops
echo     await test.step('Navigate to Laptops section', async () => {
echo       await homePage.navigateToLaptops();
echo       await expect(page).toHaveURL(/.*path=18/);
echo     });
echo.
echo     // 4. Agregar MacBook Pro al carrito
echo     await test.step('Add MacBook Pro to cart', async () => {
echo       await productsPage.addProductToCart(testData.products.macbook);
echo       const alertText = await productsPage.getText(productsPage.successAlert);
echo       expect(alertText).toContain('Success: You have added');
echo     });
echo.
echo     // 5. Buscar y agregar Samsung Galaxy Tablet
echo     await test.step('Search and add Samsung Galaxy Tablet', async () => {
echo       await homePage.searchProduct(testData.products.samsungTablet);
echo       await productsPage.addProductToCart(testData.products.samsungTablet);
echo       const alertText = await productsPage.getText(productsPage.successAlert);
echo       expect(alertText).toContain('Success: You have added');
echo     });
echo.
echo     // 6. Ir al carrito y eliminar MacBook Pro
echo     await test.step('Remove MacBook Pro from cart', async () => {
echo       await cartPage.goToCart();
echo       await cartPage.removeProduct(testData.products.macbook);
echo       const items = await cartPage.getCartItems();
echo       expect(items.length).toBe(1);
echo     });
echo.
echo     // 7. Agregar otra unidad de Samsung Galaxy Tablet
echo     await test.step('Add another Samsung Galaxy Tablet unit', async () => {
echo       await cartPage.updateProductQuantity(testData.products.samsungTablet, 2);
echo       const quantityInput = await page.$eval(cartPage.quantityInput, el => el.value);
echo       expect(quantityInput).toBe('2');
echo     });
echo.
echo     // 8. Completar proceso de compra
echo     await test.step('Complete checkout process', async () => {
echo       await cartPage.proceedToCheckout();
echo       await checkoutPage.fillBillingDetails(testData.user);
echo       await checkoutPage.completeCheckout();
echo.
echo       const successMessage = await checkoutPage.getSuccessMessage();
echo       expect(successMessage).toContain('Your order has been placed!');
echo     });
echo   });
echo.
echo   test('Test password reset functionality', async ({ page }) => {
echo     await test.step('Test password reset', async () => {
echo       await homePage.goToLogin();
echo       await loginPage.goToForgottenPassword();
echo.
echo       await loginPage.fillField(loginPage.emailInput, testData.user.email);
echo       await loginPage.clickElement('input[value="Continue"]');
echo.
echo       const successMessage = await loginPage.getText('.alert-success');
echo       expect(successMessage).toContain('An email with a confirmation link');
echo     });
echo   });
echo });
) > tests\critical-flows.spec.js
echo ✅ tests/critical-flows.spec.js creado

REM Crear utils/helpers.js
echo Creando utils/helpers.js...
(
echo class Helpers {
echo   static generateRandomEmail() {
echo     return 'test' + Math.random().toString(36).substring(2, 10) + '@example.com';
echo   }
echo.
echo   static async takeScreenshot(page, name) {
echo     await page.screenshot({ path: 'screenshots/' + name + '-' + Date.now() + '.png' });
echo   }
echo.
echo   static async waitForNavigation(page) {
echo     await page.waitForNavigation({ waitUntil: 'networkidle' });
echo   }
echo }
echo.
echo module.exports = Helpers;
) > utils\helpers.js
echo ✅ utils/helpers.js creado

REM Crear README.md
echo Creando README.md...
(
echo # OpenCart Automation Project
echo.
echo ## Prerequisites
echo - Node.js 16+
echo - npm
echo.
echo ## Installation
echo ```bash
echo npm install
echo npx playwright install
echo ```
echo.
echo ## Run Tests
echo ```bash
echo # Headless mode
echo npm test
echo.
echo # Headed mode
echo npm run test:headed
echo.
echo # Generate HTML report
echo npm run test:report
echo.
echo # View report
echo npm run show-report
echo ```
echo.
echo ## Project Structure
echo - `pages/`: Page Object Model classes
echo - `tests/`: Test files
echo - `utils/`: Helper functions
echo - `reports/`: Test execution reports
echo - `videos/`: Execution videos (generated automatically)
echo.
echo ## Test Flows Covered
echo 1. Complete user registration
echo 2. Validate login functionality
echo 3. Test password reset functionality
echo 4. Navigate to Laptops section
echo 5. Add MacBook Pro to cart
echo 6. Search and add Samsung Galaxy Tablet
echo 7. Remove MacBook Pro from cart
echo 8. Add another Samsung Galaxy Tablet unit
echo 9. Complete checkout process
) > README.md
echo ✅ README.md creado

REM Crear .gitignore
echo Creando .gitignore...
(
echo node_modules/
echo reports/
echo test-results/
echo screenshots/
echo playwright-report/
echo .DS_Store
echo *.log
) > .gitignore
echo ✅ .gitignore creado

echo.
echo ========================================
echo    PROYECTO CREADO EXITOSAMENTE!
echo ========================================
echo.
echo 📋 Próximos pasos:
echo 1. Instalar dependencias: npm install
echo 2. Instalar Playwright: npx playwright install
echo 3. Ejecutar pruebas: npm test
echo.
echo 🎯 El proyecto incluye automatización para:
echo    - Registro de usuario
echo    - Inicio de sesión
echo    - Restablecimiento de contraseña
echo    - Navegación a Laptops
echo    - Agregar productos al carrito
echo    - Proceso de checkout completo
echo.

pause