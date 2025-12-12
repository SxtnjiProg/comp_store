// app/javascript/controllers/tab_controller.js

import { Controller } from "@hotwired/stimulus"
import * as bootstrap from "bootstrap" // Імпорт Bootstrap JS

// Connects to data-controller="tab"
export default class extends Controller {
  connect() {
    this.initBootstrapTabs()
  }

  // Примусова ініціалізація вкладок Bootstrap
  initBootstrapTabs() {
    // Шукаємо всі кнопки вкладок у цьому елементі (ul nav-pills)
    const triggerTabList = this.element.querySelectorAll('button[data-bs-toggle="tab"]')

    triggerTabList.forEach(triggerEl => {
      // Ініціалізуємо об'єкт Tab
      new bootstrap.Tab(triggerEl)

      // Додаємо обробник кліку для перемикання
      triggerEl.addEventListener('click', (event) => {
        event.preventDefault()
        // Викликаємо метод show() для перемикання вкладки
        bootstrap.Tab.getInstance(triggerEl).show()
      })
    })
  }
}