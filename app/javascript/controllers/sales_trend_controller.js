import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, range: String }
  static targets = ["chart"]

  connect() {
    this.chart = null
    this.range = this.rangeValue || "7d"
    this.chartType = "line"
    this.fetchAndRender()
  }

  selectChartType(event) {
    this.chartType = event.currentTarget.dataset.chartType
    this.updateChartTypeButtons()
    this.fetchAndRender()
  }

  updateChartTypeButtons() {
    document.getElementById("line-chart-btn").className =
      "px-4 py-1 rounded-lg text-base font-medium transition " +
      (this.chartType === "line" ? "bg-blue-50 text-blue-700" : "text-gray-700 hover:bg-gray-100")
    document.getElementById("bar-chart-btn").className =
      "px-4 py-1 rounded-lg text-base font-medium transition " +
      (this.chartType === "bar" ? "bg-blue-50 text-blue-700" : "text-gray-700 hover:bg-gray-100")
    document.getElementById("stacked-bar-btn").className =
      "px-4 py-1 rounded-lg text-base font-medium transition " +
      (this.chartType === "stacked" ? "bg-blue-50 text-blue-700" : "text-gray-700 hover:bg-gray-100")
  }

  fetchAndRender() {
    fetch(`${this.urlValue}?range=${this.range}`)
      .then(res => res.json())
      .then(data => this.renderChart(data))
  }

  renderChart({ labels, sales, subscriptions, refunds }) {
    if (this.chart) this.chart.destroy();
    const ctx = this.chartTarget.getContext('2d');
    let type = this.chartType === "stacked" ? "bar" : this.chartType;
    let datasets = [];

    if (this.chartType === "stacked") {
      datasets = [
        {
            label: "Sales",
            data: sales,
            backgroundColor: "#3b82f6",
            borderColor: "#3b82f6",
            stack: "stack1"
        },
        {
            label: "Subscriptions",
            data: subscriptions,
            backgroundColor: "#22c55e",
            borderColor: "#22c55e",
            stack: "stack1"
        },
        {
            label: "Refunds",
            data: refunds,
            backgroundColor: "#ef4444",
            borderColor: "#ef4444",
            stack: "stack1"
        }
      ];
    } else {
      datasets = [
        {
            label: "Sales",
            data: sales,
            backgroundColor: "#3b82f6",
            borderColor: "#3b82f6",
            tension: 0.4,
            pointRadius: 5,
            pointBackgroundColor: "#3b82f6"
        }
      ];
    }

    let options = {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: true } },
      scales: {
        y: {
          beginAtZero: true,
          ...(this.chartType === "stacked" && { stacked: true })
        },
        x: {
          ...(this.chartType === "stacked" && { stacked: true })
        }
      }
    };

    this.chart = new window.Chart(ctx, {
        type: type,
        data: {
            labels: labels,
            datasets: datasets
        },
        options: options
    });

    document.getElementById('chart-placeholder').classList.add('hidden');
    this.chartTarget.classList.remove('hidden');
  }

  setRange(event) {
    this.range = event.currentTarget.dataset.range
    this.fetchAndRender()
  }
}
