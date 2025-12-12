// app/javascript/controllers/form_submit_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  // Ціль: елементи input, які викликатимуть відправку
  static targets = ["input"]

  // Метод, який викликається при зміні (check/uncheck)
  submit(event) {
    // Шукаємо батьківський елемент-форму
    this.element.closest("form").requestSubmit();
  }
}