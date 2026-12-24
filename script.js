const theme = document.querySelector("#theme");
const root = document.documentElement;
function setTheme(light) {
  root.dataset.theme = light ? "light" : "dark";
  theme.setAttribute("aria-pressed", String(light));
  theme.title = light ? "Switch to dark mode" : "Switch to light mode";
}
setTheme(root.dataset.theme === "light");
theme.hidden = false;
theme.onclick = () => {
  setTheme(root.dataset.theme !== "light");
  try {
    localStorage.setItem("orbit-theme", root.dataset.theme);
  } catch {}
};

for (const link of document.querySelectorAll("a[data-case]")) {
  const dialog = document.getElementById(link.dataset.case);
  if (typeof dialog?.showModal !== "function") continue;
  link.addEventListener("click", (event) => {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    dialog.showModal();
    dialog.scrollTop = 0;
  });
}

for (const dialog of document.querySelectorAll("dialog")) {
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) dialog.close();
  });
}

function animateOrbit(orbit) {
  const planets = [...orbit.querySelectorAll(".planet")];
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  let visible = true;
  let flights = [];
  const duration = 54000;

  function updatePlayback() {
    const idle =
      reduced.matches ||
      !visible ||
      document.hidden ||
      orbit.matches(":focus-within, :has(.planet:hover), :has(.planet:active)") ||
      document.querySelector("dialog[open]");
    for (const flight of flights) {
      if (idle) flight.pause();
      else flight.play();
    }
  }

  // Sample each SVG ellipse only when its viewport changes. The browser interpolates
  // the resulting transforms without running JS on each frame.
  function positionPlanets() {
    const elapsed = flights[0]?.currentTime ?? 0;
    for (const flight of flights) flight.cancel();
    flights = planets.map((planet) => {
      const track = document.getElementById(planet.dataset.track);
      const matrix = track.getCTM();
      const rx = track.rx.baseVal.value;
      const ry = track.ry.baseVal.value;
      const start = (Number(planet.dataset.phase) * Math.PI) / 180;
      const frames = Array.from({ length: 181 }, (_, i) => {
        const angle = start + (i * Math.PI) / 90;
        const point = new DOMPoint(rx * Math.cos(angle), ry * Math.sin(angle)).matrixTransform(matrix);
        return { transform: `translate3d(${point.x}px, ${point.y}px, 0)` };
      });
      const flight = planet.animate(frames, { duration, iterations: Infinity });
      flight.currentTime = elapsed;
      return flight;
    });
    updatePlayback();
  }
  reduced.addEventListener("change", updatePlayback);
  for (const event of ["pointerenter", "pointerleave", "focus", "blur"]) {
    for (const link of planets) link.addEventListener(event, updatePlayback);
  }
  document.addEventListener("visibilitychange", updatePlayback);
  new IntersectionObserver(
    ([entry]) => {
      visible = entry.intersectionRatio >= 0.12;
      updatePlayback();
    },
    { threshold: 0.12 },
  ).observe(orbit);
  new ResizeObserver(positionPlanets).observe(orbit);
}

const orbit = document.querySelector(".orbits");
if (orbit) animateOrbit(orbit);
