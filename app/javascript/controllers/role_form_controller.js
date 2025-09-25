import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "selectedPermissions"]

  connect() {
    this.updateSelectedPermissions()
  }

  selectAll() {
    this.checkboxTargets.forEach(checkbox => {
      checkbox.checked = true
    })
    this.updateSelectedPermissions()
  }

  clearAll() {
    this.checkboxTargets.forEach(checkbox => {
      checkbox.checked = false
    })
    this.updateSelectedPermissions()
  }

  updateSelectedPermissions() {
    const selectedPermissions = this.checkboxTargets
      .filter(checkbox => checkbox.checked)
      .map(checkbox => checkbox.nextElementSibling.textContent.trim())
    
    if (selectedPermissions.length === 0) {
      this.selectedPermissionsTarget.innerHTML = '<span class="text-sm text-gray-500 italic">No permissions selected</span>'
    } else {
      const maxVisible = 5
      const visiblePermissions = selectedPermissions.slice(0, maxVisible)
      const remainingCount = selectedPermissions.length - maxVisible
      
      let html = ''
      
      // Add green pills for visible permissions
      visiblePermissions.forEach(permission => {
        html += `<span class="inline-block bg-green-100 text-green-800 text-xs px-3 py-1 rounded-full border border-green-200 font-medium mr-1 mb-1">${permission}</span>`
      })
      
      // Add gray pill for remaining count if any
      if (remainingCount > 0) {
        html += `<span class="inline-block bg-gray-100 text-gray-700 text-xs px-3 py-1 rounded-full border border-gray-200 font-medium mr-1 mb-1">+${remainingCount} more</span>`
      }
      
      this.selectedPermissionsTarget.innerHTML = html
    }
  }
} 