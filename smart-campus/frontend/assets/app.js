// frontend/assets/app.js - Shared Utilities

const API_BASE = '../../'; // relative to dashboard pages

//
async function api(path, options = {}) {
  const base = window.API_BASE || '/smart-campus/';
  try {
    const res = await fetch(base + path, {
      credentials: 'include',
      headers: { 'Content-Type': 'application/json', ...(options.headers || {}) },
      ...options,
    });
    const data = await res.json();
    return data;
  } catch (e) {
    console.error('API Error:', e);
    return { success: false, error: e.message };
  }
}

async function get(path)       { return api(path); }
async function post(path, body){ return api(path, { method: 'POST', body: JSON.stringify(body) }); }

// 
async function checkAuth(requiredRole = null) {
  const data = await get('auth/login.php?action=check');
  if (!data.success) {
    window.location.href = window.AUTH_REDIRECT || '/smart-campus/frontend/login.html';
    return null;
  }
  if (requiredRole && data.user.role !== requiredRole) {
    toast('Access denied for your role.', 'error');
    window.location.href = '/smart-campus/frontend/login.html';
    return null;
  }
  return data.user;
}

async function logout() {
  await get('auth/login.php?action=logout');
  window.location.href = window.AUTH_REDIRECT || '/smart-campus/frontend/login.html';
}

// 
function toast(msg, type = 'info', duration = 3500) {
  let container = document.getElementById('toast-container');
  if (!container) {
    container = document.createElement('div');
    container.id = 'toast-container';
    document.body.appendChild(container);
  }
  const t = document.createElement('div');
  t.className = `toast ${type}`;
  t.textContent = msg;
  container.appendChild(t);
  setTimeout(() => t.remove(), duration);
}

// 
const $ = (sel, ctx = document) => ctx.querySelector(sel);
const $$ = (sel, ctx = document) => [...ctx.querySelectorAll(sel)];

function setHTML(sel, html) {
  const el = $(sel);
  if (el) el.innerHTML = html;
}

function loading(sel, msg = 'Loading...') {
  setHTML(sel, `<div class="loader-wrap"><div class="spinner"></div></div>`);
}

function emptyState(sel, icon, title, sub = '') {
  setHTML(sel, `
    <div class="empty-state">
      <div class="empty-icon">${icon}</div>
      <h4>${title}</h4>
      ${sub ? `<p>${sub}</p>` : ''}
    </div>
  `);
}

// 
function badgeStatus(status) {
  const map = { on: 'success', off: 'neutral', faulty: 'danger' };
  return `<span class="badge badge-${map[status] || 'neutral'}">${status}</span>`;
}
function badgeHealth(h) {
  return `<span class="badge health-${h} badge">${h.charAt(0).toUpperCase()+h.slice(1)}</span>`;
}
function badgeSeverity(s) {
  return `<span class="badge sev-${s}">${s}</span>`;
}
function badgePriority(p) {
  return `<span class="badge pri-${p}">${p}</span>`;
}
function badgeTicketStatus(s) {
  const map = { open: 'danger', in_progress: 'warning', resolved: 'success', cancelled: 'neutral' };
  return `<span class="badge badge-${map[s]}">${s.replace('_',' ')}</span>`;
}
function timeAgo(ts) {
  if (!ts) return '—';
  const diff = (Date.now() - new Date(ts)) / 1000;
  if (diff < 60)   return 'just now';
  if (diff < 3600) return Math.floor(diff/60) + 'm ago';
  if (diff < 86400)return Math.floor(diff/3600) + 'h ago';
  return Math.floor(diff/86400) + 'd ago';
}
function formatDT(ts) {
  if (!ts) return '—';
  return new Date(ts).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' });
}


function openModal(id) {
  const m = document.getElementById(id);
  if (m) m.classList.add('open');
}
function closeModal(id) {
  const m = document.getElementById(id);
  if (m) m.classList.remove('open');
}

// Close modal on overlay click
document.addEventListener('click', e => {
  if (e.target.classList.contains('modal-overlay')) {
    e.target.classList.remove('open');
  }
});

// Nav active state
function setActiveNav(id) {
  $$('.nav-item').forEach(n => n.classList.remove('active'));
  const el = document.getElementById(id);
  if (el) el.classList.add('active');
}

// Section switching
function showSection(id) {
  $$('.section').forEach(s => s.style.display = 'none');
  const el = document.getElementById(id);
  if (el) el.style.display = '';
}

// Populate sidebar user info
function renderUserInfo(user) {
  const initial = (user.name || 'U')[0].toUpperCase();
  const nameEl = document.getElementById('sb-user-name');
  const roleEl = document.getElementById('sb-user-role');
  const avatarEl= document.getElementById('sb-user-avatar');
  if (nameEl) nameEl.textContent = user.name;
  if (roleEl) roleEl.textContent = user.role;
  if (avatarEl) avatarEl.textContent = initial;
}

//for auto refreshing
function autoRefresh(fn, interval = 30000) {
  fn();
  return setInterval(fn, interval);
}
