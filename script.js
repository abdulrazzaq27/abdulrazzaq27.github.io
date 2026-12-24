const root = document.documentElement;
const theme = document.querySelector('.theme');
theme.hidden = false;
theme.setAttribute('aria-pressed', root.dataset.theme === 'dark');
theme.addEventListener('click', () => {
  const dark = root.dataset.theme !== 'dark';
  root.dataset.theme = dark ? 'dark' : 'light';
  theme.setAttribute('aria-pressed', dark);
  try {
    localStorage.setItem('ar-theme', root.dataset.theme);
  } catch {
    // The current page still works with storage disabled.
  }
});

const menu = document.querySelector('.menu');
const nav = document.querySelector('#nav');
const header = document.querySelector('header');
menu.hidden = false;
function setMenu(open) {
  menu.setAttribute('aria-expanded', open);
}

menu.addEventListener('click', () => setMenu(menu.getAttribute('aria-expanded') !== 'true'));
document.addEventListener('click', event => {
  if (!menu.contains(event.target)) setMenu(false);
});
document.addEventListener('focusin', event => {
  if (!nav.contains(event.target) && event.target !== menu) setMenu(false);
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && menu.getAttribute('aria-expanded') === 'true') {
    setMenu(false);
    menu.focus();
  }
});

const links = [...nav.querySelectorAll('a')];
const sections = [...document.querySelectorAll('main > section[id]')];
if (sections.length) {
  let current;
  function updateLocation() {
    const offset = header.offsetHeight + 40;
    const visible = sections.filter(section => section.getBoundingClientRect().top <= offset);
    const id = visible.at(-1)?.id || 'home';
    if (id === current) return;
    current = id;
    for (const link of links) {
      if (link.hash === '#' + id) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    }
  }
  updateLocation();
  window.addEventListener('scroll', updateLocation, { passive: true });
  window.addEventListener('resize', updateLocation);
}

for (const button of document.querySelectorAll('.print')) {
  button.hidden = false;
  button.addEventListener('click', () => window.print());
}
