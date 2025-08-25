Write-Host "Creando los Page Objects finales..." -ForegroundColor Yellow

# 1. ShoppingCartPage.js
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
    throw new Error('Product ' + productName + ' not found in cart');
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
    throw new Error('Product ' + productName + ' not found in cart');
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

# 2. CheckoutPage.js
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

Write-Host "Page Objects finales creados!" -ForegroundColor Green
Read-Host "Presiona Enter para continuar"