import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item", "checkbox", "container"]

  connect() {
    this.updateSelectedStates()
  }

  toggle(event) {
    const label = event.currentTarget
    const checkbox = label.querySelector('input[type="checkbox"]')
    const skillItem = label.querySelector('.skill-item')
    const checkmark = skillItem.querySelector('svg')

    checkbox.checked = !checkbox.checked
    
    if (checkbox.checked) {
      skillItem.classList.remove('bg-white', 'border-gray-200')
      skillItem.classList.add('bg-green-50', 'border-green-300')
      checkmark.classList.remove('hidden')
    } else {
      skillItem.classList.remove('bg-green-50', 'border-green-300')
      skillItem.classList.add('bg-white', 'border-gray-200')
      checkmark.classList.add('hidden')
    }
  }

  addCustomSkill(event) {
    event.preventDefault()
    
    const customSkill = prompt("Enter custom skill name:")
    if (customSkill && customSkill.trim()) {
      const skillName = customSkill.trim()
      
      const skillHtml = `
        <label class="relative cursor-pointer block mb-2 last:mb-0" data-action="click->skills#toggle">
          <input type="checkbox" name="cleaner[skills][]" value="${skillName}" class="sr-only" data-skills-target="checkbox" checked>
          <div class="skill-item border border-green-300 rounded-lg px-4 py-3 text-sm font-medium text-gray-900 bg-green-50 hover:bg-gray-50 transition-colors duration-200 flex items-center justify-between">
            <span>${skillName}</span>
            <i data-lucide="check" class="w-5 h-5 text-green-600"></i>
          </div>
        </label>
      `
      
      // Find the skills container (the div that contains all the skill labels)
      const skillsContainer = this.containerTarget.querySelector('div')
      const addButton = this.containerTarget.querySelector('button')
      
      // Insert the new skill before the button
      skillsContainer.insertAdjacentHTML('beforeend', skillHtml)
      
      // Reinitialize Lucide icons for the new element
      if (window.lucide) {
        window.lucide.createIcons()
      }
    }
  }

  updateSelectedStates() {
    this.checkboxTargets.forEach(checkbox => {
      const label = checkbox.closest('label')
      const skillItem = label.querySelector('.skill-item')
      const checkmark = skillItem.querySelector('i[data-lucide="check"]')

      if (checkbox.checked) {
        skillItem.classList.remove('bg-white', 'border-gray-200')
        skillItem.classList.add('bg-green-50', 'border-green-300')
        checkmark.classList.remove('hidden')
      } else {
        skillItem.classList.remove('bg-green-50', 'border-green-300')
        skillItem.classList.add('bg-white', 'border-gray-200')
        checkmark.classList.add('hidden')
      }
    })
  }
} 