{
const $ = id => document.getElementById(id);

/* ---------- navigation ---------- */
const nav = $('nav'), menu = $('menu'), dd = $('dd'), ddb = $('ddb');
const darks = [...document.querySelectorAll('.dark')];
const paintNav = () => {
  const open = nav.classList.contains('open');
  nav.classList.toggle('solid', scrollY > 20);
  nav.classList.toggle('inv', !open && darks.some(d => { const r = d.getBoundingClientRect(); return r.top <= 34 && r.bottom >= 34; }));
};
const setMenu = o => { if (o === nav.classList.contains('open')) return; nav.classList.toggle('open', o); menu.setAttribute('aria-expanded', o); menu.setAttribute('aria-label', o ? 'Close menu' : 'Open menu'); paintNav(); };
const setDD = o => { dd.classList.toggle('open', o); ddb.setAttribute('aria-expanded', o); };
menu.addEventListener('click', () => { setMenu(!nav.classList.contains('open')); if (nav.classList.contains('open')) $('ddp').querySelector('a').focus({ preventScroll: true }); });
matchMedia('(max-width: 900px)').addEventListener('change', () => setMenu(false));
// a mouse opens the panel by hovering, so its click must not close it again; touch and keyboard toggle
let byMouse = false, shut = 0;
ddb.addEventListener('pointerdown', e => { byMouse = e.pointerType === 'mouse'; });
ddb.addEventListener('click', e => { setDD(e.detail && byMouse ? true : !dd.classList.contains('open')); });
dd.addEventListener('pointerenter', e => { if (e.pointerType !== 'mouse') return; clearTimeout(shut); setDD(true); });
dd.addEventListener('pointerleave', e => { if (e.pointerType === 'mouse') shut = setTimeout(() => setDD(false), 160); });
$('links').addEventListener('click', e => { if (e.target.closest('a')) { setDD(false); setMenu(false); } });
document.addEventListener('click', e => { if (!dd.contains(e.target)) setDD(false); if (!nav.contains(e.target)) setMenu(false); });
nav.addEventListener('focusout', e => { if (e.relatedTarget && !nav.contains(e.relatedTarget)) setMenu(false); });
dd.addEventListener('focusout', e => { if (e.relatedTarget && !dd.contains(e.relatedTarget)) setDD(false); });
document.addEventListener('keydown', e => {
  if (e.key !== 'Escape') return;
  if (dd.contains(document.activeElement)) ddb.focus();
  setDD(false);
  if (nav.classList.contains('open')) { setMenu(false); menu.focus(); }
});
addEventListener('scroll', paintNav, { passive: true }); paintNav();
}
