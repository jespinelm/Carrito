const { test, expect } = require("@playwright/test");
const testData = require("./test-data");
const HomePage = require("../pages/HomePage");
const RegisterPage = require("../pages/RegisterPage");
const LoginPage = require("../pages/LoginPage");
const ProductsPage = require("../pages/ProductsPage");
const ShoppingCartPage = require("../pages/ShoppingCartPage");
const CheckoutPage = require("../pages/CheckoutPage");

// Ensure all page object classes and testData are correctly exported from their respective files.
// Example for HomePage.js:
// module.exports = class HomePage { /* ... */ }

// Check that all required methods exist in page objects and testData
// Example structure for testData.js:
// module.exports = {
//   user: { email: "test@example.com", password: "password123", ... },
//   products: { macbook: "MacBook Pro", samsungTablet: "Samsung Galaxy Tablet" }
// };

test.describe("OpenCart Critical Flows", () => {
  let homePage, registerPage, loginPage, productsPage, cartPage, checkoutPage;

  test.beforeEach(async ({ page }) => {
    homePage = new HomePage(page);
    registerPage = new RegisterPage(page);
    loginPage = new LoginPage(page);
    productsPage = new ProductsPage(page);
    cartPage = new ShoppingCartPage(page);
    checkoutPage = new CheckoutPage(page);
    
    await homePage.navigateTo();
  });

  test("Complete critical user journey", async ({ page }) => {
    // 1. Registro de usuario
    await test.step("Complete user registration", async () => {
      await homePage.goToRegister();
      await registerPage.completeRegistration(testData.user);
      const successMessage = await registerPage.getSuccessMessage();
      expect(successMessage).toContain("Account");
      // Log out after registration to ensure Login link is visible
      await homePage.logout();
    }); // <-- Close the first test.step block

    // 2. Validar inicio de sesión
    await test.step("Validate login functionality", async () => {
      await homePage.goToLogin();
      await loginPage.login(testData.user.email, testData.user.password);
      await expect(page).toHaveURL(/.*route=account\/account/);
    });

    // 3. Navegar a Laptops
    await test.step("Navigate to Laptops section", async () => {
      await homePage.navigateToLaptops();
      await expect(page).toHaveURL(/.*path=18/);
    });

    // 4. Agregar MacBook Pro al carrito
    await test.step("Add MacBook Pro to cart", async () => {
      await productsPage.addProductToCart(testData.products.macbook);
      const alertText = await productsPage.getText(productsPage.successAlert);
      expect(alertText).toContain("Success: You have added");
    });

    // 5. Buscar y agregar Samsung Galaxy Tablet
    await test.step("Search and add Samsung Galaxy Tablet", async () => {
      await homePage.searchProduct(testData.products.samsungTablet);
      await productsPage.addProductToCart(testData.products.samsungTablet);
      const alertText = await productsPage.getText(productsPage.successAlert);
      expect(alertText).toContain("Success: You have added");
    });

    // 6. Ir al carrito y eliminar MacBook Pro
    await test.step("Remove MacBook Pro from cart", async () => {
      await cartPage.goToCart();
      await cartPage.removeProduct(testData.products.macbook);
      const items = await cartPage.getCartItems();
      expect(items.length).toBe(1);
      await cartPage.updateProductQuantity(testData.products.samsungTablet, 2);
      // Wait for the quantity input to update before checking its value
      await page.waitForSelector(cartPage.quantityInput, { state: "visible" });
      const quantityInput = await page.$eval(cartPage.quantityInput, el => el.value);
      expect(quantityInput).toBe("2");
    });

    // 8. Completar proceso de compra
    await test.step("Complete checkout process", async () => {
      await cartPage.proceedToCheckout();
      await checkoutPage.fillBillingDetails(testData.user);
      await checkoutPage.completeCheckout();
      
      const successMessage = await checkoutPage.getSuccessMessage();
      expect(successMessage).toContain("Your order has been placed!");
    });
  }); // <-- Close the test function
}); // <-- Close the describe block
