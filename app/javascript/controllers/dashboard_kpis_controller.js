import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["cards"]
  static values = { url: String }

  connect() {
    this.range = "7d"
    this.fetchKpis()
    this.polling = setInterval(() => this.fetchKpis(), 60000)
  }

  disconnect() {
    clearInterval(this.polling)
  }

  selectRange(event) {
    this.range = event.currentTarget.dataset.range
    this.fetchKpis()
    event.currentTarget.parentElement.querySelectorAll("button").forEach(btn => {
      btn.classList.toggle("bg-blue-50", btn.dataset.range === this.range)
      btn.classList.toggle("text-blue-700", btn.dataset.range === this.range)
      btn.classList.toggle("bg-white", btn.dataset.range !== this.range)
      btn.classList.toggle("text-gray-700", btn.dataset.range !== this.range)
    })
  }

  fetchKpis() {
    fetch(`${this.urlValue}?range=${this.range}`)
      .then(response => response.json())
      .then(data => this.renderKpis(data))
  }

  renderKpis(data) {
    const sublabel = this.friendlyRangeLabel(this.range);
    this.cardsTarget.innerHTML = `
      ${this.kpiCard("Gross Sales", data.gross_sales, sublabel, "text-blue-500", "bg-blue-100", "dollar-sign", data.gross_sales_change)}
      ${this.kpiCard("Net Revenue", data.net_revenue, sublabel, "text-green-500", "bg-green-100", "dollar-sign", data.net_revenue_change)}
      ${this.kpiCard("MRR", data.mrr, sublabel, "text-indigo-500", "bg-indigo-100", "line-chart", data.mrr_change)}
      ${this.kpiCard("ARR", data.arr, sublabel, "text-purple-500", "bg-purple-100", "calendar", data.arr_change)}
      ${this.kpiCard("Refund Rate", data.refund_rate + "%", sublabel, "text-red-500", "bg-red-100", "percent", data.refund_rate_change)}
    `
    if (window.lucide) lucide.createIcons();
  }

  kpiCard(label, value, sublabel, iconColor, bgColor, iconName, change) {
    const isPositive = change > 0;
    const isNegative = change < 0;
    const changeText = isPositive ? `↑ ${change}%` : isNegative ? `↓ ${Math.abs(change)}%` : '0.0%';
    
    // Match badge color to icon color
    let badgeBg;
    if (iconColor === 'text-blue-500') {
      badgeBg = 'bg-blue-100 text-blue-700';
    } else if (iconColor === 'text-green-500') {
      badgeBg = 'bg-green-100 text-green-700';
    } else if (iconColor === 'text-indigo-500') {
      badgeBg = 'bg-indigo-100 text-indigo-700';
    } else if (iconColor === 'text-purple-500') {
      badgeBg = 'bg-purple-100 text-purple-700';
    } else if (iconColor === 'text-red-500') {
      badgeBg = 'bg-red-100 text-red-700';
    } else {
      badgeBg = 'bg-gray-100 text-gray-700';
    }

    return `
      <div class="bg-white rounded-2xl shadow p-6 flex flex-col gap-2 transition hover:shadow-lg">
        <div class="flex items-center gap-2 mb-2">
          <span class="inline-flex items-center justify-center rounded-lg w-12 h-12 ${bgColor} ${iconColor}">
            <i data-lucide="${iconName}" class="w-6 h-6"></i>
          </span>
          <span class="ml-auto px-3 py-1 rounded-full text-xs font-semibold ${badgeBg}">
            ${changeText}
          </span>
        </div>
        <div class="text-2xl text-gray-700 font-semibold tracking-tight mb-1">
          ${iconName === "percent"
            ? (typeof value === "number" ? value.toLocaleString() : value)
            : "$" + (typeof value === "number" ? value.toLocaleString() : value)
          }
        </div>
        <div class="text-gray-500 text-base font-medium mb-1  border-b pb-3 border-gray-300">${label}</div>
        <div class="text-gray-400 text-sm">${sublabel}</div>
      </div>
    `
  }

  friendlyRangeLabel(range) {
    switch (range) {
      case "7d":
        return "Last 7 days";
      case "30d":
        return "Last 30 days";
      case "90d":
        return "Last 90 days";
      case "6mo":
        return "Last 6 months";
      case "ytd":
        return "Year to date";
      default:
        return "Last 30 days";
    }
  }
}