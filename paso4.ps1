Write-Host "Creando más Page Objects..." -ForegroundColor Yellow

# 1. RegisterPage.js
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

# 2. LoginPage.js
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

# 3. ProductsPage.js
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
    throw new Error('Product ' + productName + ' not found');
  }
}

module.exports = ProductsPage;
'@
$productsPage | Out-File -FilePath "pages/ProductsPage.js" -Encoding UTF8
Write-Host "✅ pages/ProductsPage.js creado" -ForegroundColor Green

Write-Host "Más Page Objects creados!" -ForegroundColor Green
Read-Host "Presiona Enter para continuar"