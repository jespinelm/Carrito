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
