import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["template", "add_item"]
  static values = { wrapperSelector: String }

  connect() {
    this.wrapperSelector = this.wrapperSelectorValue || ".nested-form-wrapper"
  }

  add(event) {
    event.preventDefault()
    
    const content = this.templateTarget.innerHTML.replace(/{{index}}/g, new Date().getTime())
    const wrapper = document.createElement('div')
    wrapper.innerHTML = content
    wrapper.firstElementChild.classList.add(this.wrapperSelector.replace('.', ''))
    
    this.add_itemTarget.parentNode.insertBefore(wrapper.firstElementChild, this.add_itemTarget)
  }

  remove(event) {
    event.preventDefault()
    
    const wrapper = event.target.closest(this.wrapperSelector)
    if (wrapper) {
      wrapper.remove()
    }
  }
} 