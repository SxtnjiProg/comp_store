// app/javascript/controllers/callback_controller.js
import { Controller } from "@hotwired/stimulus"
import { Modal } from "bootstrap"

export default class extends Controller {
  static targets = [
    "floatingButton",
    "modalElement",
    "phoneInput",
    "countdownTimer",
    "callButton",
    "modalBodyContent",
    "successContent"
  ]

  static values = {
    isRunning: { type: Boolean, default: false },
    initialTime: { type: Number, default: 30 },
    currentTime: { type: Number, default: 30 }
  }

  connect() {
    if (this.modalElementTarget) {
      this.modal = new Modal(this.modalElementTarget)

      this.modalElementTarget.addEventListener(
        "hidden.bs.modal",
        this.handleModalHidden.bind(this)
      )
    } else {
      console.error("Modal element not found")
    }
  }

  // Відкриття модального вікна
  openModal() {
    if (!this.modal) {
      console.error("Modal not initialized")
      return
    }

    if (this.isRunningValue) {
      this.modal.show()
    } else {
      this.resetForm()
      this.modal.show()
    }
  }

  // Старт таймера і AJAX (симуляція)
  startCountdown(event) {
    event.preventDefault()
    
    const phone = this.phoneInputTarget.value.trim()
    if (phone.length < 5) {
      alert("Будь ласка, введіть дійсний номер телефону.")
      return
    }

    if (!this.isRunningValue) {
      this.isRunningValue = true
      this.currentTimeValue = this.initialTimeValue
      this.updateTimerDisplay()
      this.timerInterval = setInterval(this.tick.bind(this), 1000)
      
      // Показуємо блок успіху
      this.modalBodyContentTarget.classList.add('d-none')
      this.successContentTarget.classList.remove('d-none')
      
      console.log(`Запит на зворотний дзвінок надіслано на номер: ${phone}`)
    }
  }

  tick() {
    this.currentTimeValue -= 1
    this.updateTimerDisplay()

    if (this.currentTimeValue <= 0) {
      this.stopCountdown()
      this.updateFloatingButton("Готово")
    }
  }

  updateTimerDisplay() {
    const time = this.formatTime(this.currentTimeValue)
    this.countdownTimerTarget.textContent = time
    
    if (!this.modalElementTarget.classList.contains('show')) {
        this.updateFloatingButton(time)
    }
  }

  updateFloatingButton(content) {
    this.floatingButtonTarget.innerHTML = `
      <div class="d-flex flex-column align-items-center justify-content-center">
        ${content === "Готово" ? '<i class="bi bi-check-lg fs-4"></i>' : `<span class="fs-6 fw-bold">${content}</span>`}
        <span class="small">${content === "Готово" ? '' : ''}</span>
      </div>
    `
    this.floatingButtonTarget.classList.remove('btn-primary', 'btn-danger', 'btn-success')
    this.floatingButtonTarget.classList.add(content === "Готово" ? 'btn-success' : 'btn-danger')
  }

  stopCountdown() {
    clearInterval(this.timerInterval)
    this.isRunningValue = false
  }

  resetForm() {
    this.phoneInputTarget.value = ""
    this.modalBodyContentTarget.classList.remove('d-none')
    this.successContentTarget.classList.add('d-none')
    this.floatingButtonTarget.innerHTML = '<i class="bi bi-telephone-fill fs-4"></i>'
    this.floatingButtonTarget.classList.remove('btn-danger', 'btn-success')
    this.floatingButtonTarget.classList.add('btn-primary')
    this.stopCountdown()
    this.currentTimeValue = this.initialTimeValue
  }

  handleModalHidden() {
    if (this.isRunningValue) {
      this.updateTimerDisplay()
    } else {
      this.resetForm()
    }
  }

  formatTime(totalSeconds) {
    const minutes = Math.floor(totalSeconds / 60)
    const seconds = totalSeconds % 60
    return `${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`
  }

  cancelCountdown() {
    if (this.modal) this.modal.hide()
    this.resetForm()
  }
}
