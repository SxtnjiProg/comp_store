import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["select", "addressLabel", "addressInput"]

  connect() {
    // Встановлюємо початковий стан при завантаженні
    this.updateAddressField()
  }

  updateAddressField() {
    const deliveryType = this.selectTarget.value

    if (deliveryType === 'courier') {
      this.addressLabelTarget.innerText = "Ваша повна адреса (Вулиця, дім, квартира)"
      this.addressInputTarget.placeholder = "м. Київ, вул. Хрещатик 1, кв 10"
    } else if (deliveryType === 'nova_poshta') {
      this.addressLabelTarget.innerText = "Місто та номер відділення/поштомату Нової Пошти"
      this.addressInputTarget.placeholder = "м. Львів, Відділення №5"
    } else if (deliveryType === 'ukr_poshta') {
      this.addressLabelTarget.innerText = "Індекс та адреса відділення Укрпошти"
      this.addressInputTarget.placeholder = "79000, м. Львів, вул. Словацького 1"
    }
  }
}