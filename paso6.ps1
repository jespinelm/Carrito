Write-Host "Creando archivos de tests y datos..." -ForegroundColor Yellow

# 1. test-data.js
$testData = @'
const testData = {
  user: {
    firstName: "Test",
    lastName: "User",
    email: "testuser" + Math.floor(Math.random() * 10000) + "@example.com",
    telephone: "1234567890",
    password: "Test123!",
    address: "123 Test Street",
    city: "Test City",
    postCode: "12345",
    country: "United States",
    region: "Alabama"
  },
  
  products: {
    macbook: "MacBook Pro",
    samsungTablet: "Samsung Galaxy Tab"
  }
};

module.exports = testData;
'@
$testData | Out-File -FilePath "tests/test-data.js" -Encoding UTF8
Write-Host "✅ tests/test-data.js creado" -ForegroundColor Green

# 2. critical-flows.spec.js
$criticalFlows = @'
const { test, expect } = require("@playwright/test");
const testData = require("./test-data");
const HomePage = require("../pages/HomePage");
const RegisterPage = require("../pages/RegisterPage");
const LoginPage = require("../pages/LoginPage");
const ProductsPage = require("../pages/ProductsPage");
const ShoppingCartPage = require("../pages/ShoppingCartPage");
const CheckoutPage = require("../pages/CheckoutPage");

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
      expect(successMessage).toContain("Your Account Has Been Created!");
    });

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
    });

    // 7. Agregar otra unidad de Samsung Galaxy Tablet
    await test.step("Add another Samsung Galaxy Tablet unit", async () => {
      await cartPage.updateProductQuantity(testData.products.samsungTablet, 2);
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
  });

  test("Test password reset functionality", async ({ page }) => {
    await test.step("Test password reset", async () => {
      await homePage.goToLogin();
      await loginPage.goToForgottenPassword();
      
      await loginPage.fillField(loginPage.emailInput, testData.user.email);
      await loginPage.clickElement("input[value='Continue']");
      
      const successMessage = await loginPage.getText(".alert-success");
      expect(successMessage).toContain("An email with a confirmation link");
    });
  });
});
'@
$criticalFlows | Out-File -FilePath "tests/critical-flows.spec.js" -Encoding UTF8
Write-Host "✅ tests/critical-flows.spec.js creado" -ForegroundColor Green

Write-Host "Archivos de tests creados!" -ForegroundColor Green
Read-Host "Presiona Enter para continuar"