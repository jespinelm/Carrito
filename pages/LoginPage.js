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
