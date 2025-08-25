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
