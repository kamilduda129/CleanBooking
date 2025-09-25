import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "content", "searchInput", "statusTab"]
  static values = { 
    currentTab: { type: String, default: "customers" },
    searchUrl: String,
    statusUrl: String
  }

  connect() {
    this.showTab(this.currentTabValue)
    this.updateSearchPlaceholder()
    // Don't load data on connect since it's already loaded in the view
  }

  switchTab(event) {
    event.preventDefault()
    const tabName = event.currentTarget.dataset.tab
    
    // Update active tab styling
    this.tabTargets.forEach(tab => {
      tab.classList.remove('border-blue-500', 'text-blue-600')
      tab.classList.add('border-transparent', 'text-gray-500', 'hover:text-gray-700', 'hover:border-gray-300')
    })
    
    event.currentTarget.classList.remove('border-transparent', 'text-gray-500', 'hover:text-gray-700', 'hover:border-gray-300')
    event.currentTarget.classList.add('border-blue-500', 'text-blue-600')
    
    // Show the selected tab content
    this.showTab(tabName)
    
    // Update current tab value
    this.currentTabValue = tabName
    
    // Update search placeholder and button text
    this.updateSearchPlaceholder()
    this.updateAddButton(tabName)
  }

  showTab(tabName) {
    this.contentTargets.forEach(content => {
      if (content.dataset.tab === tabName) {
        content.classList.remove('hidden')
      } else {
        content.classList.add('hidden')
      }
    })
  }

  updateSearchPlaceholder() {
    const placeholders = {
      'customers': 'Search customers...',
      'cleaners': 'Search cleaners...',
      'users': 'Search agency users...'
    }
    
    // Update all search inputs
    this.searchInputTargets.forEach(input => {
      input.placeholder = placeholders[this.currentTabValue] || 'Search...'
    })
  }

  updateAddButton(tabName) {
    const buttonTexts = {
      'customers': '+ Add Customer',
      'cleaners': '+ Add Cleaner',
      'users': '+ Add User'
    }
    
    const buttonUrls = {
      'customers': '/agency/customers/new',
      'cleaners': '/agency/cleaners/new',
      'users': '/agency/users/new'
    }
    
    // Find and update the add button
    const addButton = document.querySelector('[data-add-button]')
    if (addButton) {
      addButton.textContent = buttonTexts[tabName] || '+ Add'
      addButton.href = buttonUrls[tabName] || '#'
      
      // Check if button should be hidden based on role demo
      const roleDemoController = this.application.getControllerForElementAndIdentifier(document.querySelector('[data-controller*="role-demo"]'), 'role-demo')
      if (roleDemoController) {
        // Get current role from role display
        const roleDisplay = document.querySelector('[data-role-demo-target="roleDisplay"]')
        if (roleDisplay) {
          const currentRole = roleDisplay.textContent.trim()
          const restrictedRoles = ["Dispatcher", "Customer Support"]
          
          if (restrictedRoles.includes(currentRole)) {
            addButton.classList.add("hidden")
          } else {
            addButton.classList.remove("hidden")
          }
        }
      }
    }
  }

  async loadTabData(tabName, params = {}) {
    // Find the table container within the content element
    const contentElement = this.contentTargets.find(content => content.dataset.tab === tabName)
    if (!contentElement) return

    // Show loading state
    contentElement.innerHTML = `
      <div class="flex items-center justify-center py-12">
        <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
        <span class="ml-2 text-gray-500">Loading ${tabName}...</span>
      </div>
    `

    try {
      // Build query parameters
      const queryParams = new URLSearchParams()
      queryParams.append('tab', tabName)
      
      if (params.search) {
        queryParams.append('search', params.search)
      }
      if (params.status) {
        queryParams.append('status', params.status)
      }

      // Fetch data for the selected tab
      const response = await fetch(`/agency/customers/tab_data?${queryParams.toString()}`, {
        headers: {
          'Accept': 'text/html',
          'X-Requested-With': 'XMLHttpRequest'
        }
      })

      if (response.ok) {
        const html = await response.text()
        contentElement.innerHTML = html
      } else {
        throw new Error('Failed to load data')
      }
    } catch (error) {
      console.error('Error loading tab data:', error)
      contentElement.innerHTML = `
        <div class="text-center py-12">
          <div class="text-red-500 mb-2">Failed to load ${tabName}</div>
          <button class="text-blue-600 hover:text-blue-800" onclick="window.location.reload()">Retry</button>
        </div>
      `
    }
  }

  // Handle search across all tabs
  performSearch(event) {
    const query = event.target.value
    this.loadTabData(this.currentTabValue, { search: query })
  }

  // Handle status filtering
  filterByStatus(event) {
    event.preventDefault()
    const status = event.currentTarget.dataset.status
    
    // Update status tab styling for all status tabs
    this.statusTabTargets.forEach(tab => {
      tab.classList.remove('bg-white', 'text-gray-900', 'shadow-sm')
      tab.classList.add('text-gray-500', 'hover:text-gray-700')
    })
    
    // Emphasize the clicked button
    event.currentTarget.classList.remove('text-gray-500', 'hover:text-gray-700')
    event.currentTarget.classList.add('bg-white', 'text-gray-900', 'shadow-sm')
    
    this.loadTabData(this.currentTabValue, { status: status })
  }
}
