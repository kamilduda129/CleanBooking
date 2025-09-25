import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["overlay", "editOverlay"]

  connect() {
    // Hide modals by default
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.add("hidden")
    }
    if (this.hasEditOverlayTarget) {
      this.editOverlayTarget.classList.add("hidden")
    }
  }

  open() {
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.remove("hidden")
      document.body.classList.add("overflow-hidden")
    }
  }

  openCreate() {
    const createModal = document.querySelector('[data-modal-target="createModal"]')
    if (createModal) {
      createModal.classList.remove("hidden")
      document.body.classList.add("overflow-hidden")
    }
  }

  openEdit(event) {
    event.preventDefault()
    const roleId = event.currentTarget.getAttribute('data-role-id')
    const teamId = event.currentTarget.getAttribute('data-team-id')
    const giftCardId = event.currentTarget.getAttribute('data-gift-card-id')
    const customerId = event.currentTarget.getAttribute('data-customer-id')
    
    if (roleId) {
      this.loadEditRoleForm(roleId)
    } else if (teamId) {
      this.openEditTeam(event)
    } else if (giftCardId) {
      this.openEditGiftCard(event)
    } else if (customerId) {
      this.openEditCustomer(event)
    }
  }

  openEditTeam(event) {
    event.preventDefault()
    const teamId = event.currentTarget.getAttribute('data-team-id')
    const teamName = event.currentTarget.getAttribute('data-team-name')
    const teamMemberIds = event.currentTarget.getAttribute('data-team-member-ids')
    
    // Populate the edit form
    const nameField = document.querySelector('#edit-team-form input[name="team[name]"]')
    const form = document.querySelector('#edit-team-form')
    
    if (nameField) {
      nameField.value = teamName || ''
    }
    
    if (form) {
      form.action = `/agency/teams/${teamId}`
    }
    
    // Set selected cleaner IDs for edit modal
    if (teamMemberIds) {
      window.editSelectedCleanerIds = new Set(teamMemberIds.split(',').filter(id => id.trim() !== ''))
    } else {
      window.editSelectedCleanerIds = new Set()
    }
    
    // Set current team name for client-side validation
    window.currentEditTeamName = teamName || ''
    
    this.editOverlayTarget.classList.remove("hidden")
    document.body.classList.add("overflow-hidden")
    
    // Dispatch custom event to notify that edit modal is opened
    document.dispatchEvent(new CustomEvent('editModalOpened'))
  }

  openEditGiftCard(event) {
    event.preventDefault()
    const button = event.currentTarget
    
    // Get gift card data from data attributes
    const giftCardId = button.getAttribute('data-gift-card-id')
    const giftCardCode = button.getAttribute('data-gift-card-code')
    const giftCardDisplayId = button.getAttribute('data-gift-card-display-id')
    const amount = button.getAttribute('data-gift-card-amount')
    const expiresAt = button.getAttribute('data-gift-card-expires-at')
    const recipientName = button.getAttribute('data-gift-card-recipient-name')
    const recipientEmail = button.getAttribute('data-gift-card-recipient-email')
    const personalMessage = button.getAttribute('data-gift-card-personal-message')
    
    // Find the edit modal and populate the form
    const editModal = document.querySelector('[data-modal-type="edit"]')
    if (editModal) {
      const form = editModal.querySelector('#edit-gift-card-form')
      if (form) {
        // Update form action URL
        form.action = `/agency/gift_cards/${giftCardId}`
        
        // Update gift card display info
        const codeElement = editModal.querySelector('#edit-gift-card-code')
        const idElement = editModal.querySelector('#edit-gift-card-id')
        if (codeElement) codeElement.textContent = giftCardCode || 'CLEAN-2025-XXXX'
        if (idElement) idElement.textContent = giftCardDisplayId || 'gc_0000000000'
        
        // Populate form fields directly
        const amountField = form.querySelector('input[name="gift_card[amount]"]')
        const expiresAtField = form.querySelector('input[name="gift_card[expires_at]"]')
        const recipientNameField = form.querySelector('input[name="gift_card[recipient_name]"]')
        const recipientEmailField = form.querySelector('input[name="gift_card[recipient_email]"]')
        const personalMessageField = form.querySelector('textarea[name="gift_card[personal_message]"]')
        
        // Set values directly from data attributes
        if (amountField) amountField.value = amount || ''
        if (expiresAtField) expiresAtField.value = expiresAt || ''
        if (recipientNameField) recipientNameField.value = recipientName || ''
        if (recipientEmailField) recipientEmailField.value = recipientEmail || ''
        if (personalMessageField) personalMessageField.value = personalMessage || ''
        
        console.log('Form fields populated from data attributes')
      }
      
      // Show the edit modal
      editModal.classList.remove("hidden")
      document.body.classList.add("overflow-hidden")
      console.log('Edit modal shown')
    }
  }

  openEditCustomer(event) {
    event.preventDefault()
    const button = event.currentTarget
    const customerId = button.getAttribute('data-customer-id')
    
    // Find the edit modal
    const editModal = document.querySelector('[data-modal-target="editModal"]')
    if (editModal) {
      // Dispatch custom event with customer data
      const customEvent = new CustomEvent('editModalOpened', {
        detail: {
          customerId: customerId
        }
      })
      document.dispatchEvent(customEvent)
      
      // Show the edit modal
      editModal.classList.remove("hidden")
      document.body.classList.add("overflow-hidden")
    }
  }

  async loadEditRoleForm(roleId) {
    try {
      const response = await fetch(`/admin/roles/${roleId}/edit`)
      const html = await response.text()
      
      // Extract just the form content from the response
      const parser = new DOMParser()
      const doc = parser.parseFromString(html, 'text/html')
      const formContent = doc.querySelector('form')
      
      if (formContent) {
        document.getElementById('edit-role-form-container').innerHTML = formContent.outerHTML
        this.editOverlayTarget.classList.remove("hidden")
        document.body.classList.add("overflow-hidden")
      }
    } catch (error) {
      console.error('Error loading edit role form:', error)
    }
  }

  async loadEditGiftCardForm(giftCardId) {
    try {
      
      const response = await fetch(`/agency/gift_cards/${giftCardId}/edit`)
      
      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`)
      }
      
      const html = await response.text()
      
      // Parse the HTML to extract form field values
      const parser = new DOMParser()
      const doc = parser.parseFromString(html, 'text/html')
      
      // Find the edit modal and populate the form
      const editModal = document.querySelector('[data-modal-type="edit"]')
      if (editModal) {
        const form = editModal.querySelector('#edit-gift-card-form')
        if (form) {
          // Update form action URL
          form.action = `/agency/gift_cards/${giftCardId}`
          
          // Update CSRF token if needed
          const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
          if (csrfToken) {
            const authenticityTokenField = form.querySelector('input[name="authenticity_token"]')
            if (authenticityTokenField) {
              authenticityTokenField.value = csrfToken
            }
          }
          
          // Populate form fields with gift card data
          const amountField = form.querySelector('input[name="gift_card[amount]"]')
          const expiresAtField = form.querySelector('input[name="gift_card[expires_at]"]')
          const recipientNameField = form.querySelector('input[name="gift_card[recipient_name]"]')
          const recipientEmailField = form.querySelector('input[name="gift_card[recipient_email]"]')
          const personalMessageField = form.querySelector('textarea[name="gift_card[personal_message]"]')
          
          // Extract values from the loaded form
          const loadedForm = doc.querySelector('form')
          if (loadedForm) {
            const loadedAmountField = loadedForm.querySelector('input[name="gift_card[amount]"]')
            const loadedExpiresAtField = loadedForm.querySelector('input[name="gift_card[expires_at]"]')
            const loadedRecipientNameField = loadedForm.querySelector('input[name="gift_card[recipient_name]"]')
            const loadedRecipientEmailField = loadedForm.querySelector('input[name="gift_card[recipient_email]"]')
            const loadedPersonalMessageField = loadedForm.querySelector('textarea[name="gift_card[personal_message]"]')
            
            // Populate fields
            if (amountField && loadedAmountField) amountField.value = loadedAmountField.value
            if (expiresAtField && loadedExpiresAtField) expiresAtField.value = loadedExpiresAtField.value
            if (recipientNameField && loadedRecipientNameField) recipientNameField.value = loadedRecipientNameField.value
            if (recipientEmailField && loadedRecipientEmailField) recipientEmailField.value = loadedRecipientEmailField.value
            if (personalMessageField && loadedPersonalMessageField) personalMessageField.value = loadedPersonalMessageField.value
            
            console.log('Form fields populated successfully')
          }
        } else {
          console.error('Could not find edit form')
        }
        
        // Show the edit modal
        editModal.classList.remove("hidden")
        document.body.classList.add("overflow-hidden")
        console.log('Edit modal shown')
      } else {
        console.error('Could not find edit modal')
      }
    } catch (error) {
      console.error('Error loading edit gift card form:', error)
      // Show error message in modal
      const editModal = document.querySelector('[data-modal-type="edit"]')
      if (editModal) {
        const formContainer = editModal.querySelector('#edit-gift-card-form-container')
        if (formContainer) {
          formContainer.innerHTML = `
            <div class="text-center py-8">
              <div class="text-red-500 mb-4">Error loading form</div>
              <div class="text-sm text-gray-500">Please try again or refresh the page.</div>
            </div>
          `
        }
      }
    }
  }

  close() {
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.add("hidden")
      document.body.classList.remove("overflow-hidden")
    }
    if (this.hasEditOverlayTarget) {
      this.editOverlayTarget.classList.add("hidden")
      document.body.classList.remove("overflow-hidden")
    }
    
    // Close any edit modals
    const editModals = document.querySelectorAll('[data-modal-type="edit"]')
    editModals.forEach(modal => {
      modal.classList.add("hidden")
    })
    
    // Close customer edit modal
    const customerEditModal = document.querySelector('[data-modal-target="editModal"]')
    if (customerEditModal) {
      customerEditModal.classList.add("hidden")
    }
    
    document.body.classList.remove("overflow-hidden")
  }

  stopPropagation(event) {
    event.stopPropagation()
  }

  // Handle form submission
  submitForm(event) {
    const form = event.target.closest('form')
    if (form) {
      form.submit()
    }
  }
} 