import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  async fetch(event) {
    event.preventDefault()
    const response = await fetch(this.element.href, {
      headers: { Accept: "text/vnd.turbo-stream.html" }
    })
    const html = await response.text()
    Turbo.renderStreamMessage(html)
  }
}
