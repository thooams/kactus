import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["quantity", "unitPrice", "vatRate", "totalHt", "totalTtc"]

  calculate() {
    const qty = parseFloat(this.quantityTarget.value) || 0
    const price = parseFloat(this.unitPriceTarget.value) || 0
    const vat = parseFloat(this.vatRateTarget.value) || 0

    const totalHt = qty * price
    const totalTtc = totalHt * (1 + vat / 100)

    const fmt = new Intl.NumberFormat("fr-FR", { style: "currency", currency: "EUR" })

    this.totalHtTarget.textContent = fmt.format(totalHt)
    this.totalTtcTarget.textContent = fmt.format(totalTtc)
  }
}
