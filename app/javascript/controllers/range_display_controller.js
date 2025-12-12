// app/javascript/controllers/range_display_controller.js
import { Controller } from "@hotwired/stimulus"

// Цей контролер оновлює текстове поле поруч із повзунком
export default class extends Controller {
  static targets = [ "slider", "display" ]

  connect() {
    this.updateDisplay() // Оновити при завантаженні
  }

  // Цей метод викликається, коли повзунок рухається
  updateDisplay() {
    const value = this.sliderTarget.value
    // Форматуємо (просто додаємо " ₴")
    this.displayTarget.textContent = `${value} ₴`
  }
}