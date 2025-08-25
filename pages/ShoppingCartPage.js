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
