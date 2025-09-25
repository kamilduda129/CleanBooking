import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "spinner"]

  connect() {
    this.debounceTimeout = null
    this.debounceDelay = 300 // milliseconds
  }

  perform() {
    // Clear existing timeout
    if (this.debounceTimeout) {
      clearTimeout(this.debounceTimeout)
    }

    // Show spinner
    if (this.hasSpinnerTarget) {
      this.spinnerTarget.classList.remove("hidden")
    }

    // Set new timeout
    this.debounceTimeout = setTimeout(() => {
      this.executeSearch()
    }, this.debounceDelay)
  }

  executeSearch() {
    const searchTerm = this.inputTarget.value.trim()
    const currentUrl = new URL(window.location)
    
    // Update search parameter
    if (searchTerm) {
      currentUrl.searchParams.set('search', searchTerm)
    } else {
      currentUrl.searchParams.delete('search')
    }
    
    // Reset to first page when searching
    currentUrl.searchParams.delete('page')
    
    // Navigate to new URL
    window.location.href = currentUrl.toString()
  }

  // Handle Enter key to search immediately
  handleKeydown(event) {
    if (event.key === 'Enter') {
      event.preventDefault()
      
      // Clear timeout to prevent double search
      if (this.debounceTimeout) {
        clearTimeout(this.debounceTimeout)
      }
      
      this.executeSearch()
    }
  }

  disconnect() {
    if (this.debounceTimeout) {
      clearTimeout(this.debounceTimeout)
    }
  }
} 