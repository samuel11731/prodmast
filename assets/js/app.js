// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import { Socket } from "phoenix"
import { LiveSocket } from "phoenix_live_view"
import { hooks as colocatedHooks } from "phoenix-colocated/prodmast"
import topbar from "../vendor/topbar"

import AOS from "aos"

AOS.init({
  duration: 800,
  once: false,
  mirror: true,
  anchorPlacement: 'top-bottom',
  offset: 100,
})

// Recalculate offsets after all images/fonts are fully loaded
window.addEventListener('load', AOS.refresh)

// Re-calculate when LiveView patches the DOM
window.addEventListener("phx:page-loading-stop", _info => AOS.refresh())


let Hooks = {}

Hooks.CountUp = {
  mounted() {
    let targetNum = parseInt(this.el.dataset.target, 10);
    let duration = 2000;

    let observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          if (!this.hasRun) {
            this.hasRun = true;
            let startTime = null;

            let step = (currentTime) => {
              if (!startTime) startTime = currentTime;
              let progress = Math.min((currentTime - startTime) / duration, 1);
              let easeOut = 1 - Math.pow(1 - progress, 3);
              this.el.innerText = Math.floor(easeOut * targetNum) + "+";
              if (progress < 1) {
                this.animationFrameId = window.requestAnimationFrame(step);
              }
            };
            this.animationFrameId = window.requestAnimationFrame(step);
          }
        } else {
          this.hasRun = false;
          if (this.animationFrameId) {
            window.cancelAnimationFrame(this.animationFrameId);
          }
          this.el.innerText = "0+";
        }
      });
    }, { threshold: 0.5 });

    observer.observe(this.el);
  }
}

Hooks.GrowBar = {
  mounted() {
    let targetHeight = this.el.dataset.targetHeight || "100%";

    let observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          this.el.style.height = targetHeight;
        } else {
          this.el.style.height = "0px";
        }
      });
    }, { threshold: 0.1 });

    observer.observe(this.el);
  }
}

Hooks.Flash = {
  mounted() {
    let hide = () => this.el.querySelector("button")?.click();
    this.timer = setTimeout(hide, 3000);
    this.progressBar = this.el.querySelector(".flash-progress");

    if (this.progressBar) {
      this.animation = this.progressBar.animate(
        [{ width: '100%' }, { width: '0%' }],
        { duration: 3000, fill: 'forwards', easing: 'linear' }
      );
    }

    this.el.addEventListener("mouseenter", () => {
      clearTimeout(this.timer);
      if (this.animation) this.animation.pause();
    });

    this.el.addEventListener("mouseleave", () => {
      let remaining = 3000;
      if (this.animation) {
        remaining = 3000 - (this.animation.currentTime % 3000);
        this.animation.play();
      }
      this.timer = setTimeout(hide, remaining);
    });
  },
  destroyed() {
    clearTimeout(this.timer);
    if (this.animation) this.animation.cancel();
  }
}


Hooks.CashFlowChart = {
  mounted() {
    // 20 data points from 18 Oct → 9 Nov
    const labels = [
      "18 Oct", "19 Oct", "20 Oct", "21 Oct", "22 Oct",
      "23 Oct", "24 Oct", "25 Oct", "26 Oct", "27 Oct",
      "28 Oct", "29 Oct", "30 Oct", "31 Oct", "1 Nov",
      "2 Nov", "3 Nov", "4 Nov", "8 Nov", "9 Nov"
    ]
    const income = [3200, 1800, 2400, 4100, 2900, 1500, 3800, 4800, 2200, 3500, 1900, 2700, 3300, 2100, 1600, 2900, 2100, 1400, 3900, 2500]
    const expense = [-900, -1800, -100, -2100, -1200, -700, -2600, -3200, -800, -1500, -1100, -1900, -1100, -100, -600, -1800, -900, -700, -2100, -5500]

    // Start all bars at zero so the animation grows them from flat
    const zeroIncome = income.map(() => 0)
    const zeroExpense = expense.map(() => 0)

    // Store on this so updated() can reference them
    this._income = income
    this._expense = expense

    this.chart = new Chart(this.el, {
      type: "bar",
      data: {
        labels,
        datasets: [
          {
            label: "Income",
            data: zeroIncome,
            backgroundColor: "#035862",
            borderRadius: 4,
            barThickness: 24,
            base: 300,
            stack: "cashflow"
          },
          {
            label: "Expense",
            data: zeroExpense,
            backgroundColor: "#00d480",
            borderRadius: 4,
            barThickness: 24,
            base: -300,
            stack: "cashflow"
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        animation: {
          duration: 900,
          easing: "easeOutQuart"
        },
        plugins: {
          legend: { display: false },
          tooltip: {
            callbacks: {
              label: (ctx) => `KSh ${Math.abs(ctx.parsed.y).toLocaleString()}`
            }
          }
        },
        scales: {
          x: {
            stacked: true,
            grid: { display: false },
            border: { display: false },
            ticks: {
              color: "#9ca3af",
              font: { size: 10 },
              callback: function (val, idx) {
                const shown = ["18 Oct", "25 Oct", "3 Nov", "9 Nov"]
                return shown.includes(labels[idx]) ? labels[idx] : ""
              }
            }
          },
          y: {
            stacked: true,
            min: -3000,
            max: 5000,
            grid: { color: "#f1f5f9" },
            border: { display: false },
            ticks: {
              color: "#9ca3af",
              font: { size: 10 },
              callback: (val) => {
                if (val === 5000) return "5K"
                if (val === 0) return "0"
                if (val === -3000) return "3K"
                return ""
              }
            }
          }
        }
      },
      plugins: [{
        id: "zeroLine",
        afterDraw(chart) {
          const { ctx, scales: { x, y } } = chart
          const zeroY = y.getPixelForValue(0)
          ctx.save()
          ctx.beginPath()
          ctx.moveTo(x.left, zeroY)
          ctx.lineTo(x.right, zeroY)
          ctx.strokeStyle = "#afb4b1"
          ctx.lineWidth = 1
          ctx.stroke()
          ctx.restore()
        }
      }]
    })

    this._populated = false

    // Animate bars growing when chart scrolls into view, reset on exit
    this.observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          if (!this._populated) {
            this._populated = true
            this.chart.data.datasets[0].data = income
            this.chart.data.datasets[1].data = expense
            this.chart.update()
          }
        } else {
          if (this._populated) {
            this._populated = false
            this.chart.data.datasets[0].data = zeroIncome
            this.chart.data.datasets[1].data = zeroExpense
            this.chart.update("none")   // instant reset (no animation)
          }
        }
      })
    }, { threshold: 0.3 })

    this.observer.observe(this.el)
  },

  // Called every time LiveView patches the DOM (e.g. sidebar open/close)
  updated() {
    if (!this.chart) return

    // Let the browser settle layout changes, then resize the chart
    setTimeout(() => {
      this.chart.resize()

      // If chart is in view but has been reset, re-populate
      const rect = this.el.getBoundingClientRect()
      const isVisible = rect.top < window.innerHeight && rect.bottom > 0
      if (isVisible && !this._populated) {
        this._populated = true
        this.chart.data.datasets[0].data = this._income
        this.chart.data.datasets[1].data = this._expense
        this.chart.update()
      }
    }, 50)
  },

  destroyed() {
    if (this.observer) this.observer.disconnect()
    if (this.chart) this.chart.destroy()
  }
}

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks, ...Hooks },
})

// Show progress bar on live navigation and form submits
topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" })
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({ detail: reloader }) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if (keyDown === "c") {
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if (keyDown === "d") {
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

