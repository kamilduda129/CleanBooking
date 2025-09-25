import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    document.addEventListener('click', this.handleClickOutside.bind(this))
  }

  disconnect() {
    document.removeEventListener('click', this.handleClickOutside.bind(this))
  }

  toggle(event) {
    event.stopPropagation()

    document.querySelectorAll('[data-controller="dropdown"]').forEach((el) => {
      if (el !== this.element) {
        el.querySelector('[data-dropdown-target="menu"]')?.classList.add("hidden");
      }
    });
    

    this.menuTarget.classList.toggle('hidden')
  }

  hide() {
    this.menuTarget.classList.add('hidden')
  }

  handleClickOutside(event) {
    if (!this.element.contains(event.target)) {
      this.hide()
    }
  }
} 