import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "filterButton"]

  connect() {
    // Set default active button to "Today"
    this.showContent("Today")
  }

  switchView(event) {
    const buttonName = event.currentTarget.textContent.trim()
    this.showContent(buttonName)
    
    // Update button states
    this.filterButtonTargets.forEach(button => {
      button.classList.remove('bg-blue-100', 'text-blue-700')
      button.classList.add('bg-gray-100', 'text-gray-700', 'hover:bg-gray-200')
    })
    event.currentTarget.classList.remove('bg-gray-100', 'text-gray-700', 'hover:bg-gray-200')
    event.currentTarget.classList.add('bg-blue-100', 'text-blue-700')
  }

  showContent(buttonName) {
    // Update the content area to show the button name
    this.contentTarget.innerHTML = `
      <div class="text-center py-12">
        <h3 class="text-lg font-medium text-gray-900">${buttonName} View</h3>
        <p class="text-gray-500">This is the ${buttonName} view content.</p>
      </div>
    `
  }
}