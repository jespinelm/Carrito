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
