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
