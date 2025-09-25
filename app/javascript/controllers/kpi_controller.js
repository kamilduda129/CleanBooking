import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card", "skeleton"]
  static values = { 
    url: String,
    refreshInterval: { type: Number, default: 60000 }
  }

  connect() {
    this.loadData()
    this.startRefreshTimer()
  }

  async loadData() {
    try {
      this.showSkeletons()
      
      const response = await fetch(this.urlValue)
      const data = await response.json()
      
      this.updateCards(data)
      this.hideSkeletons()
    } catch (error) {
      console.error('Failed to load KPI data:', error)
      this.hideSkeletons()
    }
  }

  showSkeletons() {
    this.skeletonTargets.forEach(skeleton => skeleton.classList.remove('hidden'))
    this.cardTargets.forEach(card => card.classList.add('hidden'))
  }

  hideSkeletons() {
    this.skeletonTargets.forEach(skeleton => skeleton.classList.add('hidden'))
    this.cardTargets.forEach(card => card.classList.remove('hidden'))
  }
}
