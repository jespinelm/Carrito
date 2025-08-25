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
