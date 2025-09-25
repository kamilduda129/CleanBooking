import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "preview", "placeholder", "removeButton"]

  connect() {
    this.maxFileSize = 5 * 1024 * 1024 // 5MB
    this.allowedTypes = ['image/jpeg', 'image/jpg', 'image/png']
  }

  selectFile(event) {
    event.preventDefault()
    this.inputTarget.click()
  }

  handleFileSelect(event) {
    const file = event.target.files[0]
    
    if (!file) return

    // Validate file type
    if (!this.allowedTypes.includes(file.type)) {
      alert('Please select a valid image file (JPG, PNG)')
      this.resetInput()
      return
    }

    // Validate file size
    if (file.size > this.maxFileSize) {
      alert('File size must be less than 5MB')
      this.resetInput()
      return
    }

    // Display preview
    this.displayPreview(file)
  }

  displayPreview(file) {
    const reader = new FileReader()
    
    reader.onload = (e) => {
      // Hide placeholder
      if (this.hasPlaceholderTarget) {
        this.placeholderTarget.classList.add('hidden')
      }
      
      // Show preview
      this.previewTarget.classList.remove('hidden')
      this.previewTarget.src = e.target.result
      
      // Show remove button
      if (this.hasRemoveButtonTarget) {
        this.removeButtonTarget.classList.remove('hidden')
      }
    }
    
    reader.readAsDataURL(file)
  }

  resetInput() {
    this.inputTarget.value = ''
    if (this.hasPlaceholderTarget) {
      this.placeholderTarget.classList.remove('hidden')
    }
    this.previewTarget.classList.add('hidden')
    if (this.hasRemoveButtonTarget) {
      this.removeButtonTarget.classList.add('hidden')
    }
  }

  removeFile(event) {
    event.preventDefault()
    this.resetInput()
    
    // Set the hidden field to indicate avatar should be removed
    const removeField = document.getElementById('remove_avatar')
    if (removeField) {
      removeField.value = 'true'
    }
  }
} 