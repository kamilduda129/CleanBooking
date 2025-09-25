import { Application } from "@hotwired/stimulus"

const application = Application.start()
application.debug = false
window.Stimulus   = application

export { application }

document.addEventListener("DOMContentLoaded", () => {
  if (window.lucide) lucide.createIcons();
});
