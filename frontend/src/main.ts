import { initRouter } from "./router/router.js";

// Initialize the application once the DOM is fully loaded.
document.addEventListener("DOMContentLoaded", () => {
  // Initialize client-side routing and render the initial page.
  initRouter();
});
