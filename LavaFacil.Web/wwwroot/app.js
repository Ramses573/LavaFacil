'use strict';
const $ = (selector, root = document) => root.querySelector(selector);
const app = $('#app');
const footerYear = $('#footer-year');
if (footerYear) footerYear.textContent = new Date().getFullYear();
const state = { token: '', user: null, configured: false, needsAccount: false, connection: null, offline: false, clients: [], profile: null, change: '', historyClient: null, preferences: null, prefsLoaded: false, focusPassword: false, routeVersion: 0, mail: null, mailReady: false, correoConfigurado: false, mantenimientosReady: false, landing: false, activacionPendiente: false, correoVerificado: true };
const escapeHtml = value => String(value ?? '').replace(/[&<>"']/g, ch => ({ '&':'&amp;', '<':'&lt;', '>':'&gt;', '"':'&quot;', "'":'&#39;' })[ch]);
const currency = value => new Intl.NumberFormat('es-CR', { style:'currency', currency:'CRC', maximumFractionDigits:0 }).format(value);
const isStaff = () => ['Empleado', 'Administrador'].includes(state.user?.role);
const fmtCantidad = value => new Intl.NumberFormat('es-CR').format(value);
const PAGINACION_TAMANO = 10;
const paginacionEstado = new Map();
const paginacionListas = new Map();
function paginasVisibles(actual, total) {
  if (total <= 7) return Array.from({ length: total }, (_, i) => i + 1);
  const set = new Set([1, total, actual - 2, actual - 1, actual, actual + 1, actual + 2].filter(n => n >= 1 && n <= total));
  const numeros = [...set].sort((a, b) => a - b);
  const salida = [];
  let previo = 0;
  for (const n of numeros) {
    if (previo && n - previo > 1) salida.push('…');
    salida.push(n);
    previo = n;
  }
  return salida;
}
function paginarLista(clave, filas, tbody, dibujarFila, opciones = {}) {
  if (!tbody) return;
  const tamano = opciones.tamano || PAGINACION_TAMANO;
  const total = filas.length;
  const paginas = Math.max(1, Math.ceil(total / tamano));
  let pagina = opciones.reiniciar ? 1 : (paginacionEstado.get(clave) || 1);
  pagina = Math.min(Math.max(1, pagina), paginas);
  paginacionEstado.set(clave, pagina);
  paginacionListas.set(clave, { filas, tbody, dibujarFila, opciones: { ...opciones, tamano } });
  const inicio = (pagina - 1) * tamano;
  const visibles = filas.slice(inicio, inicio + tamano);
  const vacio = opciones.vacio || `<tr><td colspan="${opciones.columnas || 6}" class="table-empty">No hay registros para mostrar.</td></tr>`;
  tbody.innerHTML = visibles.length ? visibles.map(dibujarFila).join('') : vacio;
  if (typeof opciones.alRenderizar === 'function') opciones.alRenderizar();

  const seccion = tbody.closest('section') || tbody.closest('.table-card');
  if (!seccion) return;
  let nav = seccion.nextElementSibling;
  if (!nav || !nav.classList.contains('pagination') || nav.dataset.paginador !== clave) {
    nav = document.createElement('nav');
    nav.className = 'pagination';
    nav.dataset.paginador = clave;
    seccion.insertAdjacentElement('afterend', nav);
  }
  if (total <= tamano) { nav.remove(); return; }

  const fin = Math.min(inicio + tamano, total);
  nav.setAttribute('aria-label', `Paginación de ${opciones.etiqueta || clave}`);
  nav.innerHTML = `<span class="pagination-info">Mostrando ${fmtCantidad(inicio + 1)}–${fmtCantidad(fin)} de ${fmtCantidad(total)}</span>` +
    `<div class="pagination-pages">` +
    `<button type="button" class="pagination-flecha" data-pagina="anterior" ${pagina === 1 ? 'disabled' : ''} aria-label="Página anterior">‹</button>` +
    paginasVisibles(pagina, paginas).map(n => n === '…'
      ? '<span class="pagination-ellipsis" aria-hidden="true">…</span>'
      : `<button type="button" data-pagina="${n}" class="${n === pagina ? 'is-active' : ''}" ${n === pagina ? 'aria-current="page"' : ''}>${n}</button>`).join('') +
    `<button type="button" class="pagination-flecha" data-pagina="siguiente" ${pagina === paginas ? 'disabled' : ''} aria-label="Página siguiente">›</button>` +
    `</div>` +
    `<label class="pagination-size">Por página <select data-tamano>${[10, 20, 50].map(n => `<option value="${n}" ${n === tamano ? 'selected' : ''}>${n}</option>`).join('')}</select></label>`;
}
document.addEventListener('click', evento => {
  const boton = evento.target.closest('.pagination [data-pagina]');
  if (!boton || boton.disabled) return;
  const clave = boton.closest('[data-paginador]')?.dataset.paginador;
  const lista = paginacionListas.get(clave);
  if (!lista) return;
  const total = Math.max(1, Math.ceil(lista.filas.length / (lista.opciones.tamano || PAGINACION_TAMANO)));
  let pagina = paginacionEstado.get(clave) || 1;
  const valor = boton.dataset.pagina;
  if (valor === 'anterior') pagina -= 1;
  else if (valor === 'siguiente') pagina += 1;
  else pagina = Number(valor);
  pagina = Math.min(Math.max(1, pagina), total);
  paginacionEstado.set(clave, pagina);
  paginarLista(clave, lista.filas, lista.tbody, lista.dibujarFila, lista.opciones);
});
document.addEventListener('change', evento => {
  const selector = evento.target.closest('.pagination [data-tamano]');
  if (!selector) return;
  const clave = selector.closest('[data-paginador]')?.dataset.paginador;
  const lista = paginacionListas.get(clave);
  if (!lista) return;
  lista.opciones.tamano = Number(selector.value) || PAGINACION_TAMANO;
  paginacionEstado.set(clave, 1);
  paginarLista(clave, lista.filas, lista.tbody, lista.dibujarFila, lista.opciones);
});
function notify(message) { $('#toast').textContent = message; $('#toast').hidden = false; clearTimeout(notify.timer); notify.timer = setTimeout(() => $('#toast').hidden = true, 5500); }
async function request(path, body) {
  const response = await fetch('/api/' + path, { method: body === undefined ? 'GET' : 'POST', credentials:'same-origin', headers: body === undefined ? {} : { 'Content-Type':'application/json', 'X-CSRF-TOKEN':state.token }, body: body === undefined ? undefined : JSON.stringify(body) });
  const payload = await response.json().catch(() => ({}));
  if (!response.ok) {
    if (response.status === 401 && path !== 'login') { state.user = null; location.hash = 'login'; }
    const error = new Error(payload.error || 'No se pudo completar la operación.');
    error.status = response.status; error.payload = payload;
    throw error;
  }
  return payload;
}
function recordConnection(result) {
  if (!result.server) return;
  const previous = state.connection?.server;
  state.change = previous && previous !== result.server ? `Conexión restablecida. Esta operación fue atendida por ${result.server} (antes: ${previous}).` : '';
  state.connection = result;
  state.offline = false;
  updateStatus();
}
function statusCard() { return `<section class="card connection"><h2>Estado de conexión</h2><div class="connection-details"></div><button class="button light check-connection" type="button">Comprobar conexión</button></section>`; }
function updateStatus() {
  const result = state.connection;
  document.querySelectorAll('.connection-details').forEach(el => {
    el.innerHTML = `<p><span class="dot ${state.offline ? 'offline' : ''}"></span>${state.offline ? 'No disponible' : result ? 'Conectado' : 'Sin comprobar'}</p><p>${state.offline ? 'Último servidor confirmado' : 'Servidor conectado'}: <strong>${escapeHtml(result?.server || '—')}</strong></p><p>Base de datos: <strong>${escapeHtml(result?.databaseName || '—')}</strong></p><small>${result ? 'Última operación correcta: ' + escapeHtml(new Date(result.checkedAt).toLocaleString('es-CR')) : 'Pendiente de consultar SQL Server.'}</small>`;
  });
  document.querySelectorAll('.footer-status').forEach(el => { el.textContent = state.offline ? 'Conexión no disponible · los datos visibles corresponden a la última consulta correcta.' : result ? `Datos consultados en ${result.server} · ${result.databaseName}` : 'Conexión pendiente'; });
  const available = $('#available');
  if (available) { available.textContent = state.offline ? 'Sin conexión' : result ? 'Disponible' : 'Pendiente'; available.style.color = state.offline ? '#c07938' : ''; }
  const change = $('#connection-change');
  if (change) { change.textContent = state.change; change.hidden = !state.change; }
}
function displayError(message, container = $('#page-error')) { if (container) { container.textContent = message; container.hidden = false; } else notify(message); }
function failConnection(error) { state.offline = true; updateStatus(); displayError(error.message); }
function setHeader() {
  $('#header').hidden = !state.user || state.landing;
  const pie = $('#site-footer');
  if (pie) pie.hidden = !state.user || state.landing;
  if (!state.user) return;
  $('#account-name').textContent = state.profile ? state.profile.Nombre : state.user.name;
  $('#account-role').textContent = state.user.role;
  $('#avatar').innerHTML = state.preferences?.AvatarImagen
    ? `<img src="${escapeHtml(state.preferences.AvatarImagen)}" alt="Foto de perfil">`
    : escapeHtml((state.profile?.Nombre || state.user.name).slice(0, 2).toUpperCase());
  $('#clients-nav').hidden = !isStaff();
  $('#reportes-nav').hidden = !isStaff();
  $('#admin-nav').hidden = !isStaff();
  $('#orders-nav').textContent = isStaff() ? 'Pedidos' : 'Mis pedidos';
  $('#orders-nav').hidden = !state.featuresReady;
  if (state.preferences) applyPreferences(state.preferences);
  document.querySelectorAll('nav a').forEach(a => a.classList.toggle('active', a.dataset.route === location.hash.slice(1)));
}
function page(title, subtitle, action, content) {
  app.innerHTML = `<div class="page"><div class="page-heading"><div><h1>${title}</h1><p class="subtitle">${subtitle}</p></div>${action || ''}</div><div id="page-error" class="notice error" role="alert" hidden></div><div id="connection-change" class="notice" role="status" hidden></div>${content}</div>`;
  updateStatus();
  if (!state.featuresReady && isStaff()) $('.page-heading').insertAdjacentHTML('afterend','<div class="notice">Las mejoras están pendientes de activación. Ejecuta SQL/04_Mejoras_Aplicativo.sql en la base del servidor principal y recarga esta página. Las funciones anteriores siguen disponibles.</div>');
  document.querySelectorAll('.check-connection').forEach(button => button.addEventListener('click', async () => {
    button.disabled = true;
    try { recordConnection(await request('home')); $('#page-error').hidden = true; notify('Conexión comprobada con ' + state.connection.server); }
    catch (error) { failConnection(error); } finally { button.disabled = false; }
  }));
}
function bindPassword() { document.querySelectorAll('.eye').forEach(button => button.addEventListener('click', () => {
  const input = button.previousElementSibling;
  const showing = input.type === 'password'; input.type = showing ? 'text' : 'password';
  button.setAttribute('aria-label', showing ? 'Ocultar contraseña' : 'Mostrar contraseña'); button.setAttribute('aria-pressed', String(showing));
})); }
function bindForm(form, handler) {
  form.addEventListener('submit', async event => {
    event.preventDefault(); const button = $('[type=submit]', form); const original = button.textContent;
    const errorBox = $('.form-error', form); errorBox.hidden = true; button.disabled = true; button.textContent = 'Procesando…';
    try { await handler(Object.fromEntries(new FormData(form))); }
    catch (error) { displayError(error.message, errorBox); }
    finally { button.disabled = false; button.textContent = original; }
  });
}
function showSetup() {
  app.replaceChildren($('#setup-template').content.cloneNode(true)); bindPassword();
  bindForm($('#setup-form'), async values => { await request('setup', values); state.configured = true; await refreshToken(); notify('Conexión configurada correctamente'); location.hash = 'login'; });
}
function showFirstAccount() {
  app.innerHTML = `<div class="setup-shell"><section class="card setup-card"><div class="brand auth-brand"><img src="/logo.svg" alt=""><span>Lava<span>Fácil</span></span></div><h1>Crea tu cuenta de administrador</h1><p class="muted">La base de datos está conectada y todavía no tiene cuentas. Estos datos serán los de tu perfil real.</p><form id="first-account-form" class="form-grid">${contactFields({}, true).replace('<label>Dirección (opcional)<input name="address" maxlength="250" placeholder="Dirección detallada"></label>', '')}<label>Nombre de usuario<input name="username" maxlength="50" autocomplete="username" placeholder="Ej: ramses" required></label><label>Contraseña de LavaFácil<span class="password-field"><input name="password" type="password" minlength="8" maxlength="255" autocomplete="new-password" required><button type="button" class="eye" aria-label="Mostrar contraseña" aria-pressed="false">◉</button></span><small>Al menos 8 caracteres. Es la clave para entrar a la app.</small></label><div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button class="button primary" type="submit">Crear mi cuenta</button></div></form><p class="auth-foot">Esta pantalla solo está disponible mientras no exista ningún usuario.</p></section></div>`;
  bindPassword();
  bindForm($('#first-account-form'), async values => { await request('first-account', values); state.needsAccount = false; notify('Cuenta creada. Ahora inicia sesión con tu usuario y contraseña.'); showLogin(); });
}
function showLogin() {
  app.replaceChildren($('#login-template').content.cloneNode(true)); bindPassword();
  const cta = $('#register-cta'); if (cta) cta.hidden = !state.featuresReady;
  const forgot = $('#forgot-link'); if (forgot) forgot.hidden = !(state.mailReady && state.correoConfigurado);
  const back = $('#back-home-link'); if (back) back.onclick = e => { e.preventDefault(); location.hash = 'inicio'; };
  bindForm($('#login-form'), async values => {
    const result = await request('login', values); state.user = result.user; state.profile = null; state.activacionPendiente = !!result.activacionPendiente;
    recordConnection(result); await refreshToken(); location.hash = state.activacionPendiente ? 'verificar' : 'home';
  });
}
function showSignup() {
  app.replaceChildren($('#signup-template').content.cloneNode(true)); bindPassword();
  bindForm($('#signup-form'), async values => {
    if (values.password !== values.confirmPassword) throw new Error('Las contraseñas no coinciden.');
    const result = await request('register', { identity: values.identity, name: values.name, lastName: values.lastName, phone: values.phone, email: values.email, address: values.address, username: values.username, password: values.password });
    state.user = result.user; state.profile = null; state.activacionPendiente = !!result.activacionPendiente;
    notify(state.activacionPendiente ? 'Cuenta creada. Revisa tu correo y ingresa el código para activarla.' : 'Cuenta creada. Bienvenido a LavaFácil.');
    recordConnection(result); await refreshToken(); location.hash = state.activacionPendiente ? 'verificar' : 'home';
  });
}
async function showHome(version) {
  page('Panel de inicio', 'Gestión de servicios de lavandería', '', `<div class="stats"><section class="card stat"><p class="stat-label">Servicios disponibles</p><div class="stat-line"><strong id="service-count" class="stat-value">—</strong><span class="stat-icon" aria-hidden="true">♧</span></div></section>${isStaff() ? '<section class="card stat"><p class="stat-label">Clientes registrados</p><div class="stat-line"><strong id="client-count" class="stat-value">—</strong><span class="stat-icon" aria-hidden="true">♙</span></div></section>' : '<section class="card stat"><p class="stat-label">Tu cuenta</p><div class="stat-line"><strong class="status-text">Cliente</strong><span class="stat-icon" aria-hidden="true">♙</span></div></section>'}<section class="card stat"><p class="stat-label">Conexión disponible</p><div class="stat-line"><strong id="available" class="status-text">Pendiente</strong><span class="stat-icon" aria-hidden="true">⌁</span></div></section></div><div class="home-bottom"><section class="card actions-card"><a href="#services" class="button primary"><span class="action-icon" aria-hidden="true">⌕</span> Consultar servicios</a><a href="${isStaff() ? '#register' : '#profile'}" class="button mint"><span class="action-icon" aria-hidden="true">♙</span> ${isStaff() ? 'Registrar cliente' : 'Mi perfil'}</a><a href="#profile" class="button light" id="home-change-password"><span class="action-icon" aria-hidden="true">✻</span> Cambiar clave</a></section>${statusCard()}</div>`);
  const pwdLink = $('#home-change-password'); if (pwdLink) pwdLink.onclick = () => { state.focusPassword = true; };
  try {
    const result = await request('home'); if (version !== state.routeVersion) return;
    recordConnection(result); $('#service-count').textContent = result.rows[0].ServiciosActivos;
    if (isStaff()) $('#client-count').textContent = result.rows[0].ClientesActivos;
    if (!state.profile) { const profile = await request('profile'); if (version !== state.routeVersion) return; recordConnection(profile); state.profile = profile.rows[0]; setHeader(); }
    if (state.featuresReady) {
      if (!state.preferences) { const prefs = await request('preferences'); if (version !== state.routeVersion) return; state.preferences = prefs.rows[0]; setHeader(); }
      $('.actions-card').insertAdjacentHTML('beforeend', '<a href="#new-order" class="button primary">+ Solicitar servicios</a><a href="#orders" class="button light">Consultar pedidos</a>');
    }
  } catch (error) { if (version === state.routeVersion) failConnection(error); }
}
async function showServices(version) {
  page('Servicios de lavandería', 'Consulta nuestros servicios y tarifas', '<button class="button primary" id="refresh-services">↻ Actualizar</button>', `<div class="services-layout"><section class="card table-card"><table><thead><tr><th>Servicio</th><th>Descripción</th><th>Tipo de cobro</th><th>Precio base</th><th>Cantidad incluida</th><th>Estado</th></tr></thead><tbody id="services-body"><tr><td colspan="6" class="table-empty">Consultando servicios…</td></tr></tbody></table></section>${statusCard()}</div><p class="footer-status"></p>`);
  async function refresh() {
    const button = $('#refresh-services'); button.disabled = true;
    try {
      const result = await request('services'); if (version !== state.routeVersion) return;
      recordConnection(result); $('#page-error').hidden = true;
      $('#services-body').innerHTML = result.rows.length ? result.rows.map(row => `<tr><td class="name-cell">${escapeHtml(row.NombreServicio)}</td><td>${escapeHtml(row.Descripcion || '—')}</td><td>${escapeHtml(({Kilogramo:'Por kilo', Uniforme:'Por uniforme', Unidad:'Por unidad'})[row.TipoCobro] || row.TipoCobro)}</td><td class="price">${currency(row.PrecioBase)}</td><td>${escapeHtml(row.CantidadIncluida)} ${row.TipoCobro === 'Kilogramo' ? 'kg' : 'unidad(es)'}</td><td><span class="badge">Activo</span></td></tr>`).join('') : '<tr><td colspan="6" class="table-empty">Aún no hay servicios activos registrados en la base de datos.</td></tr>';
    } catch (error) { if (version === state.routeVersion) { failConnection(error); if ($('#services-body').textContent.includes('Consultando')) $('#services-body').innerHTML = '<tr><td colspan="6" class="table-empty">No se pudo cargar la información. Usa Actualizar para volver a consultar.</td></tr>'; } }
    finally { if (version === state.routeVersion) button.disabled = false; }
  }
  $('#refresh-services').addEventListener('click', refresh); await refresh();
}
function contactFields(values = {}, client = false) {
  const field = (label, name, dbName, max, type = 'text', placeholder = '') => `<label>${label}<input name="${name}" type="${type}" maxlength="${max}" value="${escapeHtml(values[dbName])}" placeholder="${placeholder}" required ${type === 'email' ? 'autocomplete="email"' : ''}></label>`;
  return (client ? field('Cédula', 'identity', 'Cedula', 20, 'text', 'Ej: 1-1234-5678') : '') + field('Nombre', 'name', 'Nombre', 50, 'text', 'Ingrese el nombre') + field('Apellidos', 'lastName', 'Apellidos', 100, 'text', 'Ingrese los apellidos') + field('Teléfono', 'phone', 'Telefono', 20, 'tel', 'Ej: 8888-8888') + field('Correo electrónico', 'email', 'Email', 150, 'email', 'ejemplo@correo.com') + (client ? `<label>Dirección (opcional)<input name="address" maxlength="250" value="${escapeHtml(values.Direccion)}" placeholder="Dirección detallada"></label>` : '');
}
function showRegister() {
  page('Registrar cliente', 'Completa los datos del nuevo cliente', '', `<section class="card form-card"><form id="client-form" class="form-grid">${contactFields({}, true)}<div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button class="button primary" type="submit">✓ Guardar cliente</button><a href="#clients" class="button light">Cancelar</a></div></form></section><p class="footer-status"></p>`);
  bindForm($('#client-form'), async values => { const result = await request('clients', values); recordConnection(result); notify('Cliente registrado correctamente · ID ' + result.rows[0].IdCliente); location.hash = 'clients'; });
}
async function showClients(version) {
  page('Clientes', 'Administra los clientes y conserva su historial', '<a href="#register" class="button primary">+ Registrar cliente</a>', `<div class="list-toolbar"><input id="client-search" class="search" type="search" placeholder="Buscar por nombre, cédula o correo" aria-label="Buscar clientes"><div><button class="button light small" id="refresh-clients">↻ Actualizar</button></div></div><div id="client-editor"></div><section class="card table-card"><table><thead><tr><th>Cliente</th><th>Cédula</th><th>Teléfono</th><th>Correo electrónico</th><th>Estado</th><th>Acciones</th></tr></thead><tbody id="clients-body"><tr><td colspan="6" class="table-empty">Consultando clientes…</td></tr></tbody></table></section><p class="subtle">Si el cliente tiene pedidos o una cuenta de acceso, debe desactivarse en lugar de eliminarse.</p><p class="footer-status"></p>`);
  function editor(row) {
    $('#client-editor').innerHTML=`<section class="card form-card editor"><h2>Editar cliente</h2><form id="client-edit-form" class="form-grid">${contactFields(row,true)}<div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button class="button primary" type="submit">Guardar cambios</button><button class="button light" id="cancel-client-edit" type="button">Cancelar</button></div></form></section>`;
    $('#cancel-client-edit').onclick=()=>$('#client-editor').replaceChildren();
    bindForm($('#client-edit-form'),async values=>{const result=await request(`clients/${row.IdCliente}`,values);if(version!==state.routeVersion)return;recordConnection(result);$('#client-editor').replaceChildren();notify('Cliente actualizado correctamente');await refresh();});
    $('#client-editor input').focus();$('#client-editor').scrollIntoView({behavior:'smooth',block:'start'});
  }
  async function changeStatus(row) {
    const action=row.Activo?'desactivar':'activar';
    if(!confirm(`¿Deseas ${action} a ${row.Nombre} ${row.Apellidos}?`))return;
    const result=await request(`clients/${row.IdCliente}/status`,{active:!row.Activo});recordConnection(result);notify(`Cliente ${row.Activo?'desactivado':'activado'} correctamente`);await refresh();
  }
  async function remove(row) {
    if(!confirm(`¿Eliminar definitivamente a ${row.Nombre} ${row.Apellidos}? Esta acción solo se permite si no tiene pedidos ni cuenta de acceso.`))return;
    try{const result=await request(`clients/${row.IdCliente}/delete`,{});recordConnection(result);notify('Cliente eliminado correctamente');await refresh();}
    catch(error){displayError(error.message);}
  }
  function filaCliente(row) {
    return `<tr><td class="name-cell">${escapeHtml(row.Nombre)} ${escapeHtml(row.Apellidos)}<p class="subtle">${escapeHtml(row.Direccion||'Sin dirección')}</p></td><td>${escapeHtml(row.Cedula)}</td><td>${escapeHtml(row.Telefono)}</td><td>${escapeHtml(row.Email)}</td><td><span class="badge ${row.Activo ? '' : 'inactive'}">${row.Activo ? 'Activo' : 'Inactivo'}</span></td><td><div class="inline-actions"><button class="button light small history-client" data-id="${row.IdCliente}">Historial</button><button class="button light small edit-client" data-id="${row.IdCliente}">Editar</button><button class="button light small status-client" data-id="${row.IdCliente}">${row.Activo?'Desactivar':'Activar'}</button><button class="button danger small delete-client" data-id="${row.IdCliente}">Eliminar</button></div></td></tr>`;
  }
  function bindAccionesClientes() {
    document.querySelectorAll('.history-client').forEach(button=>button.onclick=()=>{
      const row=state.clients.find(r=>r.IdCliente===Number(button.dataset.id));
      if(!row)return;
      state.historyClient={id:row.IdCliente,name:`${row.Nombre} ${row.Apellidos}`,cedula:row.Cedula};
      if(location.hash==='#client-history')showClientHistory(state.routeVersion);else location.hash='client-history';
    });
    document.querySelectorAll('.edit-client').forEach(button=>button.onclick=()=>editor(state.clients.find(row=>row.IdCliente===Number(button.dataset.id))));
    document.querySelectorAll('.status-client').forEach(button=>button.onclick=()=>changeStatus(state.clients.find(row=>row.IdCliente===Number(button.dataset.id))).catch(error=>displayError(error.message)));
    document.querySelectorAll('.delete-client').forEach(button=>button.onclick=()=>remove(state.clients.find(row=>row.IdCliente===Number(button.dataset.id))));
  }
  function draw(reiniciar = false) {
    const term = $('#client-search').value.trim().toLocaleLowerCase('es');
    const rows = state.clients.filter(row => `${row.Nombre} ${row.Apellidos} ${row.Cedula} ${row.Email}`.toLocaleLowerCase('es').includes(term));
    paginarLista('clientes', rows, $('#clients-body'), filaCliente, {
      columnas: 6,
      reiniciar,
      etiqueta: 'clientes',
      vacio: '<tr><td colspan="6" class="table-empty">No hay clientes que mostrar.</td></tr>',
      alRenderizar: bindAccionesClientes
    });
  }
  async function refresh() {
    const button = $('#refresh-clients'); button.disabled = true;
    try { const result = await request('clients'); if (version !== state.routeVersion) return; state.clients = result.rows; recordConnection(result); $('#page-error').hidden = true; draw(); }
    catch (error) { if (version === state.routeVersion) { failConnection(error); $('#clients-body').innerHTML = '<tr><td colspan="6" class="table-empty">No se pudo consultar. Vuelve a intentar con Actualizar.</td></tr>'; } }
    finally { if (version === state.routeVersion) button.disabled = false; }
  }
  $('#client-search').addEventListener('input', () => draw(true)); $('#refresh-clients').addEventListener('click', refresh); await refresh();
}
async function showProfile(version) {
  page('Mi perfil', 'Tu información, vinculada a tu cuenta real', '', '<section class="card form-card" id="profile-content">Consultando tu perfil…</section>');
  try {
    const result = await request('profile'); if (version !== state.routeVersion) return;
    recordConnection(result); state.profile = result.rows[0]; const p = state.profile; setHeader();
    $('#profile-content').outerHTML = `<div class="profile-layout"><section class="card profile-summary"><span class="avatar">${escapeHtml(p.Nombre.slice(0, 2).toUpperCase())}</span><h2>${escapeHtml(p.Nombre)} ${escapeHtml(p.Apellidos)}</h2><span class="badge">${escapeHtml(p.TipoUsuario)}</span><p>Usuario: <strong>${escapeHtml(p.NombreUsuario)}</strong></p><p>Cédula: ${escapeHtml(p.Cedula)}</p><p class="muted">El rol y la cédula no se modifican desde esta pantalla.</p></section><section class="card form-card"><h2>Información personal</h2><form id="profile-form" class="form-grid">${contactFields(p)}<div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button type="submit" class="button primary">Guardar cambios</button><a href="#home" class="button light">Volver</a></div></form></section></div><p class="footer-status"></p>`;
    updateStatus();
    bindForm($('#profile-form'), async values => { const updated = await request('profile', values); recordConnection(updated); state.profile = updated.rows[0]; setHeader(); notify('Tu perfil se actualizó correctamente'); await showProfile(++state.routeVersion); });
    if (state.featuresReady) await extendProfile(version);
  } catch (error) { if (version === state.routeVersion) failConnection(error); }
}
async function route() {
  const version = ++state.routeVersion; const routeName = location.hash.slice(1) || (state.user ? 'home' : 'inicio');
  state.landing = false;
  if (!state.configured) { state.user = null; setHeader(); showSetup(); return; }
  if (!state.user) {
    setHeader();
    if (state.needsAccount) { showFirstAccount(); return; }
    if (routeName === 'registro') { if (!state.featuresReady) { location.hash = 'inicio'; notify('El registro todavía no está activado en la base de datos.'); return; } showSignup(); return; }
    if (routeName === 'recuperar') { if (!state.mailReady || !state.correoConfigurado) { location.hash = 'login'; notify('La recuperación por correo no está disponible en esta instalación.'); return; } showRecover(); return; }
    if (routeName === 'login') { showLogin(); return; }
    // Cualquier otra ruta sin sesión muestra la página pública de la empresa.
    if (location.hash !== '#inicio') location.hash = 'inicio';
    await showLanding(); return;
  }
  setHeader();
  if (state.activacionPendiente && state.mailReady && state.correoConfigurado && !['verificar','profile'].includes(routeName)) {
    notify('Activa tu cuenta verificando el código enviado a tu correo para continuar.');
    location.hash = 'verificar';
    return;
  }
  if (state.user && state.mailReady && window.ensureMailStatus) ensureMailStatus();
  if (!state.featuresReady && ['orders','new-order','client-account'].includes(routeName)) { location.hash='home'; notify('Las nuevas funciones están pendientes de activar en la base de datos.'); return; }
  if (state.featuresReady && !state.preferences) {
    try { const [profile,prefs] = await Promise.all([request('profile'),request('preferences')]); if(version!==state.routeVersion)return;state.profile=profile.rows[0];state.preferences=prefs.rows[0];setHeader(); }
    catch { /* La pantalla seleccionada presenta el error de conexión si continúa. */ }
  }
  if ((routeName === 'clients' || routeName === 'register') && !isStaff()) { location.hash = 'home'; notify('Esta función está disponible para empleados y administradores.'); return; }
  if (['admin','employees','users','inventory','promotions','collections','payments','empresa','reportes','client-history'].includes(routeName)) {
    if (!isStaff()) { location.hash = 'home'; notify('Esta función está disponible para empleados y administradores.'); return; }
    if (!state.mantenimientosReady) { location.hash = 'home'; notify('Los mantenimientos están pendientes de activar. Ejecuta SQL/06_Mantenimientos.sql en LavaFacil.'); return; }
    if (['users','empresa'].includes(routeName) && !isAdmin()) { location.hash = 'admin'; notify('Solo los administradores pueden hacer esto.'); return; }
  }
  switch (routeName) {
    case 'services': if(state.featuresReady) await showCatalog(version); else await showServices(version); break;
    case 'orders': await showOrders(version); break;
    case 'new-order': await showNewOrder(version); break;
    case 'client-account': if(isAdmin()) await showClientAccount(version); else { location.hash='home'; notify('Solo administradores pueden crear cuentas.'); } break;
    case 'verificar': if (!state.mailReady) { location.hash = 'home'; notify('La verificación por correo no está disponible en esta instalación.'); } else showVerify(); break;
    case 'clients': await showClients(version); break;
    case 'client-history': await showClientHistory(version); break;
    case 'register': showRegister(); break;
    case 'profile': await showProfile(version); break;
    case 'admin': showAdminHub(version); break;
    case 'employees': await showEmployees(version); break;
    case 'users': await showUsers(version); break;
    case 'inventory': await showInventory(version); break;
    case 'promotions': await showPromotions(version); break;
    case 'collections': await showCollections(version); break;
    case 'payments': await showPayments(version); break;
    case 'empresa': await showEmpresa(version); break;
    case 'reportes': await showReportes(version); break;
    default: await showHome(version);
  }
  if (state.user && typeof cargarPreferencias === 'function') cargarPreferencias();
}
async function refreshToken() { const result = await request('bootstrap'); state.token = result.token; state.needsAccount = result.needsAccount; state.featuresReady = result.featuresReady; state.mantenimientosReady = !!result.mantenimientosReady; state.mailReady = !!result.mailReady; state.correoConfigurado = !!result.correoConfigurado; state.activacionPendiente = !!result.activacionPendiente; state.correoVerificado = result.correoVerificado !== false; if (!state.mailReady) state.mail = null; }
$('#logout').addEventListener('click', async () => {
  try { await request('logout', {}); state.user = null; state.profile = null; state.preferences = null; state.prefsLoaded = false; state.mail = null; state.landing = false; state.activacionPendiente = false; state.correoVerificado = true; document.documentElement.removeAttribute('data-theme'); state.connection = null; state.change = ''; await refreshToken(); location.hash = 'inicio'; await route(); }
  catch (error) { notify(error.message); }
});
window.addEventListener('hashchange', route);
(async () => {
  try { const data = await request('bootstrap'); Object.assign(state, { token:data.token, user:data.user, configured:data.configured, needsAccount:data.needsAccount, featuresReady:data.featuresReady, mantenimientosReady:!!data.mantenimientosReady, mailReady:!!data.mailReady, correoConfigurado:!!data.correoConfigurado, activacionPendiente:!!data.activacionPendiente, correoVerificado:data.correoVerificado !== false }); if (!state.mailReady) state.mail = null; $('#loading').hidden = true; app.hidden = false; await route(); }
  catch (error) { $('#loading').textContent = 'No se pudo iniciar LavaFácil. ' + error.message; }
})();
