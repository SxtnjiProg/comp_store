import { Controller } from "@hotwired/stimulus"

/**
 * Цей контролер керує формою замовлення.
 * Він більше не є "autosave". Він реагує на клік кнопки "Зберегти",
 * валідує форму, відправляє дані в сесію через fetch,
 * і в разі успіху ховає кнопку збереження та показує блок оплати.
 */
export default class extends Controller {
  // Визначаємо наші цілі (DOM-елементи, якими керуємо)
  static targets = [
    "form",             // Сама форма <form>
    "status",           // Елемент <p> для показу статусу (Збережено, Помилка...)
    "saveButton",       // Кнопка "Зберегти"
    "paymentContainer"  // Блок <div>, який містить кнопку LiqPay
  ]

  // Метод, який викликається при кліку на "Зберегти"
  save(event) {
    // Зупиняємо стандартну поведінку кнопки (вона не повинна сабмітити форму)
    event.preventDefault()

    const form = this.formTarget

    // 1. Валідація форми
    // Використовуємо вбудовану валідацію HTML5 (поля required)
    if (!form.checkValidity()) {
      // Якщо форма не валідна, показуємо повідомлення і просимо браузер
      // показати стандартні підказки біля полів
      this.updateStatus("Будь ласка, заповніть всі обов'язкові поля.", false)
      form.reportValidity()
      return
    }

    // 2. Блокуємо кнопку і показуємо статус
    this.saveButtonTarget.disabled = true
    this.updateStatus("Збереження...", true)

    const formData = new FormData(form)

    // 3. Відправляємо дані на сервер (той самий URL, що й був)
    fetch(form.action, {
      method: 'POST',
      body: formData,
      headers: {
        // Обов'язково додаємо CSRF-токен для Rails
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Accept': 'application/json'
      }
    }).then(response => {
      if (response.ok) {
        // 4. УСПІХ
        this.updateStatus("✓ Дані збережено. Тепер можна оплатити.", true)
        
        // Ховаємо кнопку "Зберегти"
        this.saveButtonTarget.style.display = 'none'
        
        // Показуємо контейнер з кнопкою LiqPay
        if (this.hasPaymentContainerTarget) {
          this.paymentContainerTarget.style.display = 'block'
        }
      } else {
        // 5. ПОМИЛКА СЕРВЕРА
        response.json().then(data => {
            this.updateStatus(`Помилка збереження: ${data.error || response.statusText}`, false)
        }).catch(() => {
            this.updateStatus(`Помилка збереження: ${response.statusText}`, false)
        })
        this.saveButtonTarget.disabled = false // Розблокуємо кнопку
      }
    }).catch(error => {
      // 6. ПОМИЛКА МЕРЕЖІ
      console.error("Save fetch error:", error)
      this.updateStatus("Помилка мережі. Спробуйте ще раз.", false)
      this.saveButtonTarget.disabled = false // Розблокуємо кнопку
    })
  }

  // Допоміжна функція для оновлення статусу
  updateStatus(message, isSuccess) {
    if (this.hasStatusTarget) {
      this.statusTarget.textContent = message
      this.statusTarget.classList.toggle('text-success', isSuccess)
      this.statusTarget.classList.toggle('text-danger', !isSuccess)
    }
  }
}