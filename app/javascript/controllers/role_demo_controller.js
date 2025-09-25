import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["roleDisplay", "button", "addCustomerButton", "addUserButton"]

  connect() {
    // Set default role
    this.setActiveRole("Super Admin")
    this.handlePermissions("Super Admin")
  }

  selectRole(event) {
    const button = event.currentTarget
    const role = button.textContent.trim()
        
    // Update active button styling
    this.buttonTargets.forEach(btn => {
      btn.classList.remove("bg-blue-600", "text-white")
      btn.classList.add("bg-white", "text-blue-700")
    })
    
    button.classList.remove("bg-white", "text-blue-700")
    button.classList.add("bg-blue-600", "text-white")
    
    // Update role display
    this.setActiveRole(role)
    
    // Handle permissions based on role
    this.handlePermissions(role)
  }

  setActiveRole(role) {
    if (this.hasRoleDisplayTarget) {
      this.roleDisplayTarget.textContent = role
    }
  }

  handlePermissions(role) {
    // Roles that can't add users
    const restrictedRoles = ["Dispatcher", "Customer Support"]
    
    // Handle Add Customer button
    if (this.hasAddCustomerButtonTarget) {
      if (restrictedRoles.includes(role)) {
        this.addCustomerButtonTarget.classList.add("hidden")
      } else {
        this.addCustomerButtonTarget.classList.remove("hidden")
      }
    }
    
    // Handle Add User button
    if (this.hasAddUserButtonTarget) {
      if (restrictedRoles.includes(role)) {
        this.addUserButtonTarget.classList.add("hidden")
      } else {
        this.addUserButtonTarget.classList.remove("hidden")
      }
    }
    
    // Handle dynamic Add button (for tab switching)
    const addButton = document.querySelector('[data-add-button]')
    if (addButton) {
      if (restrictedRoles.includes(role)) {
        addButton.classList.add("hidden")
      } else {
        addButton.classList.remove("hidden")
      }
    }
  }
}
