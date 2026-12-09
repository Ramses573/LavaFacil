'use strict';
const isAdmin = () => state.user?.role === 'Administrador';
const orderStates = ['Pendiente','Recibido','En proceso','Listo','Entregado','Cancelado'];
const dateText = value => value ? new Date(value).toLocaleString('es-CR') : '—';
const numero = value => new Intl.NumberFormat('es-CR').format(value);
const opts = (items, current='', first='') => (first ? `<option value="">${escapeHtml(first)}</option>` : '') + items.map(x=>`<option value="${escapeHtml(x)}" ${x===current?'selected':''}>${escapeHtml(x)}</option>`).join('');
const inicialesDe = nombre => (String(nombre || '').trim().split(/\s+/).filter(Boolean).slice(0, 2).map(p => p.charAt(0)).join('') || '—').toUpperCase();
function applyPreferences(p) {
  document.documentElement.dataset.theme = ['Oceano','Bosque','Violeta'].includes(p?.Tema) ? p.Tema : 'Oceano';
  const foto = p?.AvatarImagen ? escapeHtml(p.AvatarImagen) : '';
  const iniciales = inicialesDe(state.profile?.Nombre || state.user?.name);
  document.querySelectorAll('.avatar').forEach(el => {
    if (foto) el.innerHTML = `<img src="${foto}" alt="Foto de perfil">`;
    else el.textContent = iniciales;
  });
}
async function cargarPreferencias(force = false) {
  if (!state.user || state.landing) return;
  if (state.prefsLoaded && !force) return;
  try {
    const r = await request('preferences');
    state.preferences = r.rows[0] || {};
    state.prefsLoaded = true;
    applyPreferences(state.preferences);
  } catch { /* el avatar vuelve a las iniciales */ }
}
function recortarAvatar(file) {
  return new Promise((resolve, reject) => {
    if (!file || !file.type.startsWith('image/')) return reject(new Error('Selecciona una imagen PNG, JPG o WebP.'));
    if (file.size > 5 * 1024 * 1024) return reject(new Error('La imagen no debe superar 5 MB.'));
    const lector = new FileReader();
    lector.onload = () => {
      const img = new Image();
      img.onload = () => {
        const lado = Math.min(img.width, img.height);
        const lienzo = document.createElement('canvas');
        lienzo.width = 256; lienzo.height = 256;
        lienzo.getContext('2d').drawImage(img, (img.width - lado) / 2, (img.height - lado) / 2, lado, lado, 0, 0, 256, 256);
        resolve(lienzo.toDataURL('image/jpeg', 0.85));
      };
      img.onerror = () => reject(new Error('No se pudo procesar la imagen.'));
      img.src = lector.result;
    };
    lector.onerror = () => reject(new Error('No se pudo leer la imagen.'));
    lector.readAsDataURL(file);
  });
}

/* Comprobante PDF viewer */
function viewComprobante(idPedido) {
    const url = `/api/pedidos/${idPedido}/comprobante`;
    fetch(url)
        .then(res => {
            if (!res.ok) throw new Error('No se pudo obtener el comprobante');
            return res.blob();
        })
        .then(blob => {
            const objectURL = URL.createObjectURL(blob);
            const iframe = document.getElementById(`pdf-frame-${idPedido}`);
            if (iframe) iframe.src = objectURL;
        })
        .catch(err => {
            document.getElementById('order-summary').textContent = `Error: ${err.message}`;
            document.getElementById('order-summary').classList.add('error');
        });

    document.getElementById(`comprobante-${idPedido}`).classList.remove('hidden');
    document.getElementById(`pdf-frame-${idPedido}`).src = '';
    document.getElementById(`pdf-frame-${idPedido}`).style.display = 'block';
    document.getElementById(`pdf-frame-${idPedido}`).style.height = '600px';
    document.getElementById(`comprobante-${idPedido}`).classList.remove('hidden');
    document.getElementById(`close-pdf-${idPedido}`).onclick = () => {
        document.getElementById(`comprobante-${idPedido}`).classList.add('hidden');
        document.getElementById(`pdf-frame-${idPedido}`).src = '';
        document.getElementById(`pdf-frame-${idPedido}`).style.display = 'none';
        document.getElementById(`pdf-frame-${idPedido}`).style.height = '0';
    };
}
async function showCatalog(version) {
  page('Servicios de lavandería',isAdmin()?'Administra el catálogo y consulta sus tarifas':'Elige los servicios para tu próximo pedido',
    isAdmin()?'<button id="new-service" class="button primary">+ Agregar servicio</button>':'<a href="#new-order" class="button primary">Solicitar servicios</a>',
    `<form id="catalog-filter" class="card filters"><label>Buscar servicio<input name="search" maxlength="100" placeholder="Nombre o descripción"></label>${isAdmin()?'<label class="check-label"><input type="checkbox" name="inactive"> Incluir inactivos</label>':''}<button type="submit" class="button light">Consultar</button></form><div id="service-editor"></div><div class="notice subtle">La tarifa base cubre la cantidad incluida. El excedente se cobra por cada unidad adicional. Los kilogramos admiten decimales.</div><section class="card table-card"><table><thead><tr><th>Servicio</th><th>Cobro</th><th>Tarifa base</th><th>Incluye</th><th>Adicional</th><th>Estado</th>${isAdmin()?'<th>Acciones</th>':''}</tr></thead><tbody id="catalog-body"></tbody></table></section><p class="footer-status"></p>`);
  let rows=[];
  function editor(row={}) {
    $('#service-editor').innerHTML=`<section class="card form-card editor"><h2>${row.IdServicio?'Editar servicio':'Nuevo servicio'}</h2><form id="service-form" class="form-grid"><label>Nombre<input name="name" required maxlength="100" value="${escapeHtml(row.NombreServicio)}"></label><label>Tipo de cobro<select name="chargeType">${opts(['Kilogramo','Unidad','Uniforme'],row.TipoCobro||'Unidad')}</select></label><label class="full">Descripción<textarea name="description" maxlength="250">${escapeHtml(row.Descripcion)}</textarea></label><label>Precio base (₡)<input type="number" name="basePrice" min="0" max="99999999.99" step="0.01" required value="${row.PrecioBase??0}"></label><label>Cantidad incluida<input type="number" name="includedQuantity" min="0.01" step="0.01" max="99999999.99" required value="${row.CantidadIncluida??1}"></label><label>Precio por cantidad adicional (₡)<input type="number" name="additionalPrice" min="0" max="99999999.99" step="0.01" required value="${row.PrecioAdicional??0}"></label><label>Disponibilidad<select name="active"><option value="true" ${row.Activo!==false?'selected':''}>Activo</option><option value="false" ${row.Activo===false?'selected':''}>Inactivo</option></select><small>Desactivar conserva los pedidos anteriores.</small></label><div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button type="submit" class="button primary">Guardar servicio</button><button type="button" id="cancel-service" class="button light">Cancelar</button></div></form></section>`;
    $('#cancel-service').onclick=()=>$('#service-editor').replaceChildren();
    bindForm($('#service-form'),async v=>{
      const result=await request('catalog',{id:row.IdServicio||null,name:v.name,description:v.description,chargeType:v.chargeType,basePrice:Number(v.basePrice),includedQuantity:Number(v.includedQuantity),additionalPrice:Number(v.additionalPrice),active:v.active==='true'});
      if(version!==state.routeVersion)return;
      recordConnection(result);$('#service-editor').replaceChildren();notify('Servicio guardado correctamente');await refresh();
    });
    $('#service-form input').focus();
  }
  async function refresh() {
    const form=$('#catalog-filter'), button=$('button',form);button.disabled=true;
    try {
      const values=new FormData(form);const result=await request('catalog?'+new URLSearchParams({search:values.get('search')||'',inactive:String(values.has('inactive'))}));
      if(version!==state.routeVersion)return;recordConnection(result);rows=result.rows;$('#page-error').hidden=true;
      $('#catalog-body').innerHTML=rows.length?rows.map(r=>`<tr><td class="name-cell">${escapeHtml(r.NombreServicio)}<p class="subtle">${escapeHtml(r.Descripcion)}</p></td><td>${escapeHtml(r.TipoCobro)}</td><td class="price">${currency(r.PrecioBase)}</td><td>${r.CantidadIncluida}</td><td class="price">${currency(r.PrecioAdicional||0)}</td><td><span class="badge ${r.Activo?'':'inactive'}">${r.Activo?'Activo':'Inactivo'}</span></td>${isAdmin()?`<td><div class="inline-actions"><button class="button light small edit-service" data-id="${r.IdServicio}">Editar</button><button class="button danger small delete-service" data-id="${r.IdServicio}">Eliminar</button></div></td>`:''}</tr>`).join(''):'<tr><td colspan="7" class="table-empty">No hay servicios para esta consulta.</td></tr>';
      document.querySelectorAll('.edit-service').forEach(b=>b.onclick=()=>editor(rows.find(r=>r.IdServicio===Number(b.dataset.id))));
      document.querySelectorAll('.delete-service').forEach(b=>b.onclick=async()=>{
        if(!confirm('¿Eliminar este servicio? Solo es posible si no aparece en pedidos anteriores ni tiene promociones.'))return;
        try{const result=await request('catalog/'+b.dataset.id+'/delete',{});if(version!==state.routeVersion)return;recordConnection(result);notify('Servicio eliminado');await refresh();}
        catch(e){if(version===state.routeVersion)displayError(e.message);}
      });
    }catch(e){if(version===state.routeVersion)displayError(e.message);}finally{button.disabled=false;}
  }
  $('#catalog-filter').onsubmit=e=>{e.preventDefault();refresh();};if(isAdmin())$('#new-service').onclick=()=>editor();await refresh();
}
async function showOrders(version) {
  page(isStaff()?'Consulta de pedidos':'Mis pedidos',isStaff()?'Busca por cliente, fecha, servicio y estado':'Consulta el avance y el detalle de tus solicitudes','<a href="#new-order" class="button primary">+ Nuevo pedido</a>',
    `<form id="order-filter" class="card filters"><label>${isStaff()?'Cliente, cédula o pedido':'Número de pedido'}<input name="search" maxlength="100" placeholder="Buscar"></label><label>Desde<input type="date" name="from"></label><label>Hasta<input type="date" name="to"></label><label>Estado<select name="status">${opts(orderStates,'','Todos')}</select></label><label>Servicio<select name="serviceId" id="filter-service"><option value="">Todos</option></select></label><button class="button primary" type="submit">Consultar</button><button class="button light" type="reset">Limpiar</button></form><p id="order-summary" class="order-list-note"></p><section class="card table-card"><table><thead><tr><th>Pedido</th><th>Cliente</th><th>Fecha</th><th>Estado</th><th>Total</th><th>Detalle</th></tr></thead><tbody id="orders-body"></tbody></table></section><div id="order-detail"></div><p class="footer-status"></p>`);
  try{const catalog=await request('catalog?inactive='+isAdmin());if(version!==state.routeVersion)return;$('#filter-service').insertAdjacentHTML('beforeend',catalog.rows.map(r=>`<option value="${r.IdServicio}">${escapeHtml(r.NombreServicio)}</option>`).join(''));}catch(e){if(version===state.routeVersion)displayError(e.message);}
  async function detail(id) {
    try{
      const result=await request('orders/'+id);if(version!==state.routeVersion)return;recordConnection(result);
      const r=result.rows[0];if(!r)throw new Error('Este pedido no tiene líneas para mostrar.');
      const canViewPdf=r.Estado==='Listo'||r.Estado==='Entregado';
      $('#order-detail').innerHTML=`<section class="card order-detail"><div class="detail-heading"><div><h2>Pedido #${r.IdPedido}</h2><p>${escapeHtml(r.Cliente)} · ${escapeHtml(r.Estado)}</p></div><div class="detail-actions"><button id="close-detail" class="button light small">Cerrar detalle</button>${canViewPdf?`<a href="#comprobante-${r.IdPedido}" class="button light small" id="view-pdf-${r.IdPedido}">Ver comprobante PDF</a>`:''}${isStaff()?`<button id="delete-order" class="button danger small">Eliminar pedido</button>`:''}</div></div><p>${escapeHtml(r.Observaciones||'Sin observaciones')}</p><table><thead><tr><th>Servicio</th><th>Cantidad</th><th>Base</th><th>Adicional</th><th>Subtotal</th>${isStaff()?'<th>Acciones</th>':''}</tr></thead><tbody>${result.rows.map(d=>`<tr><td>${escapeHtml(d.NombreServicio)}</td><td>${d.Cantidad} ${escapeHtml(d.TipoCobro)}</td><td>${currency(d.PrecioBase)}</td><td>${currency(d.MontoAdicional)}</td><td>${currency(d.Subtotal)}</td>${isStaff()?`<td><button class="button light small remove-line" data-id="${d.IdDetalle}">Quitar</button></td>`:''}</tr>`).join('')}</tbody></table><p class="order-total">Total: ${currency(r.Total)}</p>${canViewPdf?`<div id="comprobante-${r.IdPedido}" class="comprobante-wrapper" hidden><h3>Comprobante de pedido #${r.IdPedido}</h3><iframe id="pdf-frame-${r.IdPedido}" src="" width="100%" height="600px" style="border:1px solid #ddd;border-radius:8px;margin-bottom:10px;"></iframe><button id="close-pdf-${r.IdPedido}" class="button light small">Cerrar comprobante</button></div>`:''}${isStaff()?`<form id="status-form" class="form-grid"><label>Estado del pedido<select name="status">${opts(orderStates,r.Estado)}</select></label><div class="form-actions"><button class="button primary" type="submit">Guardar estado</button></div><div class="form-error full" role="alert" hidden></div></form>`:''}</section>`;
      if(canViewPdf){
          $('#view-pdf-'+r.IdPedido).onclick=e=>{e.preventDefault();viewComprobante(r.IdPedido);};
      }
      $('#close-detail').onclick=()=>$('#order-detail').replaceChildren();$('#order-detail').scrollIntoView({behavior:'smooth',block:'start'});
      if(isStaff()){
        bindForm($('#status-form'),async v=>{recordConnection(await request('orders/'+id+'/status',v));notify('Estado actualizado');await refresh();await detail(id);});
        const deleteOrder=$('#delete-order');
        if(deleteOrder)deleteOrder.onclick=async()=>{
          if(!confirm(`¿Eliminar definitivamente el pedido #${r.IdPedido} y todas sus líneas? Esta acción no se puede deshacer.`))return;
          try{await request('orders/'+id+'/delete',{});notify(`Pedido #${r.IdPedido} eliminado`);$('#order-detail').replaceChildren();await refresh();}
          catch(e){notify(e.message);}
        };
        document.querySelectorAll('.remove-line').forEach(b=>b.onclick=async()=>{
          if(!confirm('¿Quitar este servicio del pedido? El total se recalculará.'))return;
          try{await request('orders/detalle/'+b.dataset.id+'/delete',{});notify('Servicio quitado del pedido');await detail(id);await refresh();}
          catch(e){notify(e.message);}
        });
      }
    }catch(e){if(version===state.routeVersion)displayError(e.message);}
  }
  function filaPedido(r) {
    return `<tr><td>#${r.IdPedido}</td><td>${escapeHtml(r.Cliente)}</td><td>${escapeHtml(dateText(r.FechaPedido))}</td><td><span class="badge ${escapeHtml(r.Estado)}">${escapeHtml(r.Estado)}</span></td><td class="price">${currency(r.Total)}</td><td><button class="button light small view-order" data-id="${r.IdPedido}">Ver servicios</button></td></tr>`;
  }
  function bindPedidos() {
    document.querySelectorAll('.view-order').forEach(b=>b.onclick=()=>detail(Number(b.dataset.id)));
  }
  async function refresh(){
    const f=$('#order-filter'),button=$('[type=submit]',f);button.disabled=true;
    try{
      const values=Object.fromEntries(new FormData(f));if(values.from&&values.to&&values.from>values.to)throw new Error('La fecha inicial no puede ser posterior a la final.');
      const query=new URLSearchParams(Object.entries(values).filter(([,v])=>v!==''));const result=await request('orders?'+query);
      if(version!==state.routeVersion)return;recordConnection(result);$('#page-error').hidden=true;
      $('#order-summary').textContent=`${result.rows.length} pedidos · Total de los resultados: ${currency(result.rows.reduce((sum,r)=>sum+Number(r.Total),0))}.`;
      paginarLista('pedidos', result.rows, $('#orders-body'), filaPedido, {
        columnas: 6,
        reiniciar: true,
        etiqueta: 'pedidos',
        vacio: '<tr><td colspan="6" class="table-empty">No hay pedidos que coincidan con los filtros.</td></tr>',
        alRenderizar: bindPedidos
      });
    }catch(e){if(version===state.routeVersion)displayError(e.message);}finally{button.disabled=false;}
  }
  $('#order-filter').onsubmit=e=>{e.preventDefault();refresh();};$('#order-filter').onreset=()=>{queueMicrotask(refresh);};await refresh();
}
async function showNewOrder(version){
  page('Nuevo pedido','Agrega uno o varios servicios en una sola solicitud','<a href="#orders" class="button light">Volver a pedidos</a>','<section class="card form-card" id="new-order-content">Cargando catálogo…</section>');
  try{
    const catalog=await request('catalog');let clients=[];
    if(isStaff()){clients=(await request('clients')).rows.filter(c=>c.Activo);}
    if(version!==state.routeVersion)return;recordConnection(catalog);
    if(!catalog.rows.length){$('#new-order-content').textContent='No hay servicios activos. Un administrador debe agregar o activar servicios.';return;}
    $('#new-order-content').innerHTML=`<form id="order-form">${isStaff()?`<label>Cliente<select name="clientId" required><option value="">Seleccionar cliente</option>${clients.map(c=>`<option value="${c.IdCliente}">${escapeHtml(c.Nombre+' '+c.Apellidos+' · '+c.Cedula)}</option>`).join('')}</select></label>`:'<p>El pedido se registrará a nombre de tu cuenta de cliente.</p>'}<div id="order-lines"></div><button type="button" class="button light section-gap" id="add-line">+ Agregar otro servicio</button><p class="subtle">Cada tarifa base cubre su cantidad incluida; se suma el precio adicional por el excedente. El total definitivo se calcula con las tarifas vigentes al guardar.</p><label class="section-gap">Observaciones<textarea name="notes" maxlength="300" placeholder="Indicaciones para la lavandería"></textarea></label><p class="order-total" id="order-total">Total estimado: ₡0</p><div class="form-error" role="alert" hidden></div><div class="form-actions"><button class="button primary" type="submit">Registrar pedido</button><a class="button light" href="#orders">Cancelar</a></div></form>`;
    function total(){
      let amount=0;document.querySelectorAll('.order-line').forEach(el=>{
        const s=catalog.rows.find(r=>r.IdServicio===Number($('select',el).value));const qty=Number($('input',el).value);
        $('input',el).step=s?.TipoCobro==='Kilogramo'?'0.01':'1';
        $('input',el).min=s?.TipoCobro==='Kilogramo'?'0.01':'1';
        const subtotal=s?s.PrecioBase+Math.max(0,qty-s.CantidadIncluida)*(s.PrecioAdicional||0):0;
        amount+=subtotal;$('.line-price',el).textContent=currency(subtotal);
      });$('#order-total').textContent='Total estimado: '+currency(amount);
    }
    function add(){
      if(document.querySelectorAll('.order-line').length>=30){notify('Máximo 30 servicios por pedido');return;}
      const el=document.createElement('div');el.className='order-line';el.innerHTML=`<label>Servicio<select required><option value="">Seleccionar servicio</option>${catalog.rows.map(s=>`<option value="${s.IdServicio}">${escapeHtml(s.NombreServicio)} · ${currency(s.PrecioBase)}</option>`).join('')}</select></label><label>Cantidad<input type="number" min="1" max="10000" step="1" value="1" required></label><p class="line-price">₡0</p><button class="button light small" type="button">Quitar</button>`;
      $('button',el).onclick=()=>{el.remove();total();};$('select',el).onchange=total;$('input',el).oninput=total;$('#order-lines').append(el);total();
    }
    $('#add-line').onclick=add;add();
    bindForm($('#order-form'),async v=>{
      const lines=Array.from(document.querySelectorAll('.order-line')).map(el=>({serviceId:Number($('select',el).value),quantity:Number($('input',el).value)}));
      if(!lines.length)throw new Error('Agrega al menos un servicio.');
      if(new Set(lines.map(l=>l.serviceId)).size!==lines.length)throw new Error('Un servicio está repetido. Déjalo en una sola línea y ajusta la cantidad.');
      const result=await request('orders',{clientId:isStaff()?Number(v.clientId):null,notes:v.notes,lines});
      recordConnection(result);notify(`Pedido #${result.rows[0].IdPedido} registrado · ${currency(result.rows[0].Total)}`);location.hash='orders';
    });
  }catch(e){if(version===state.routeVersion)displayError(e.message);}
}
async function showClientAccount(version){
  page('Cuenta de cliente','Habilita el acceso de un cliente a sus pedidos y perfil','<a href="#clients" class="button light">Volver a clientes</a>','<section id="account-form-content" class="card form-card">Cargando clientes…</section>');
  try{
    const result=await request('clients');if(version!==state.routeVersion)return;
    $('#account-form-content').innerHTML=`<form id="client-account-form" class="form-grid"><label class="full">Cliente<select name="clientId" required><option value="">Seleccionar</option>${result.rows.filter(c=>c.Activo).map(c=>`<option value="${c.IdCliente}">${escapeHtml(c.Nombre+' '+c.Apellidos+' · '+c.Cedula)}</option>`).join('')}</select></label><label>Nombre de usuario<input name="username" maxlength="50" required autocomplete="off"></label><label>Contraseña inicial<input name="password" type="password" minlength="10" maxlength="255" required autocomplete="new-password"></label><p class="subtle full">Esta cuenta tendrá únicamente el rol Cliente. Entrega las credenciales al cliente por un canal privado; podrá cambiar su contraseña desde su perfil.</p><div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button class="button primary" type="submit">Crear cuenta de cliente</button></div></form>`;
    bindForm($('#client-account-form'),async v=>{await request('client-account',{...v,clientId:Number(v.clientId)});$('#client-account-form').reset();notify('Cuenta de cliente creada');});
  }catch(e){if(version===state.routeVersion)displayError(e.message);}
}
async function extendProfile(version){
  const result=await request('preferences');if(version!==state.routeVersion)return;
  state.preferences=result.rows[0];const p=state.preferences;applyPreferences(p);
  $('.profile-summary').insertAdjacentHTML('beforeend',`<p class="bio">${escapeHtml(p.Biografia)}</p>`);
  $('.page').insertAdjacentHTML('beforeend',`<section class="card form-card profile-extra"><h2>Personaliza tu perfil</h2><form id="preferences-form" class="form-grid"><input type="hidden" name="avatar" value="Iniciales"><label class="full">Foto de perfil<div class="avatar-upload"><span class="avatar avatar-lg" id="avatar-preview"></span><div class="avatar-upload-actions"><input type="file" id="avatar-file" accept="image/png,image/jpeg,image/webp"><button type="button" class="button light small" id="avatar-remove">Quitar foto</button><small>PNG, JPG o WebP hasta 5 MB. Se recorta en cuadrado y se guarda en la base.</small></div></div></label><input type="hidden" name="avatarImagen" id="avatar-imagen" value="${escapeHtml(p.AvatarImagen || '')}"><label>Colores del aplicativo<select name="theme">${opts(['Oceano','Bosque','Violeta'],p.Tema)}</select></label><label class="full">Acerca de mí<textarea name="bio" maxlength="200">${escapeHtml(p.Biografia)}</textarea></label>${!isStaff()?`<label class="full">Dirección<textarea name="address" maxlength="250">${escapeHtml(p.Direccion)}</textarea></label>`:''}<div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button class="button primary" type="submit">Guardar personalización</button></div></form></section><section class="card form-card profile-extra"><h2>Cambiar contraseña</h2><form id="password-form" class="form-grid"><label>Contraseña actual<input type="password" name="currentPassword" required maxlength="255" autocomplete="current-password"></label><label>Nueva contraseña<input type="password" name="newPassword" required minlength="10" maxlength="255" autocomplete="new-password"></label><label>Confirmar nueva contraseña<input type="password" name="confirmPassword" required minlength="10" maxlength="255" autocomplete="new-password"></label><p class="subtle">Al menos 10 caracteres. Al guardar, tendrás que iniciar sesión nuevamente en este navegador.</p><div class="form-error full" role="alert" hidden></div><div class="form-actions full"><button class="button primary" type="submit">Cambiar contraseña</button></div></form></section>`);
  if(state.focusPassword){state.focusPassword=false;const seccion=$('#password-form');if(seccion){seccion.scrollIntoView({behavior:'smooth',block:'center'});const campo=seccion.querySelector('input');if(campo)campo.focus();}}
  const avatarFile = $('#avatar-file'), avatarHidden = $('#avatar-imagen'), avatarPreview = $('#avatar-preview');
  const pintarAvatar = () => {
    if (!avatarPreview || !avatarHidden) return;
    if (avatarHidden.value) avatarPreview.innerHTML = `<img src="${avatarHidden.value}" alt="Foto de perfil">`;
    else avatarPreview.textContent = inicialesDe(state.profile?.Nombre || state.user?.name);
  };
  if (avatarFile && avatarHidden && avatarPreview) {
    avatarFile.onchange = async () => {
      try {
        if (!avatarFile.files[0]) return;
        avatarHidden.value = await recortarAvatar(avatarFile.files[0]);
        pintarAvatar();
      } catch (error) { notify(error.message); avatarFile.value = ''; }
    };
    $('#avatar-remove').onclick = () => { avatarHidden.value = ''; avatarFile.value = ''; pintarAvatar(); };
    pintarAvatar();
  }
  bindForm($('#preferences-form'),async v=>{const saved=await request('preferences',v);if(version!==state.routeVersion)return;state.preferences=saved.rows[0];state.prefsLoaded=true;applyPreferences(state.preferences);$('.bio').textContent=state.preferences.Biografia;notify('Personalización guardada');});
  bindForm($('#password-form'),async v=>{
    if(v.newPassword!==v.confirmPassword)throw new Error('Las contraseñas nuevas no coinciden.');
    await request('password',{currentPassword:v.currentPassword,newPassword:v.newPassword});state.user=null;state.profile=null;state.preferences=null;document.documentElement.removeAttribute('data-theme');await refreshToken();location.hash='login';notify('Contraseña actualizada. Inicia sesión nuevamente.');
  });
}
// Añadir la acción al listado existente sin duplicar su lógica de consulta.
const originalShowClients=showClients;
showClients=async function(version){await originalShowClients(version);if(version===state.routeVersion&&isAdmin()&&state.featuresReady)$('.page-heading').insertAdjacentHTML('beforeend','<a href="#client-account" class="button light">Crear cuenta de cliente</a>');};
/* --- Reportes: gráficos SVG y exportación CSV --- */
const paletaReportes = ['#2f7d6d','#4aa3a2','#7fb069','#e0a458','#c9605a','#8c78b5','#5a9bd4','#b58a5a'];

function cortarTexto(texto, maximo) { const t = String(texto ?? ''); return t.length > maximo ? t.slice(0, maximo - 1) + '…' : t; }
const nombreCorto = texto => {
  const s = String(texto ?? '').replace(/^Lavado de /i, '').replace(/^Lavado, /i, '');
  return s ? s.charAt(0).toUpperCase() + s.slice(1) : s;
};

const compacto = (valor, prefijo = '') => {
  const n = Number(valor) || 0;
  const abs = Math.abs(n);
  if (abs >= 1e6) return prefijo + (n / 1e6).toLocaleString('es-CR', { maximumFractionDigits: 1 }) + ' M';
  if (abs >= 1e3) return prefijo + (n / 1e3).toLocaleString('es-CR', { maximumFractionDigits: 1 }) + ' mil';
  return prefijo + numero(Math.round(n));
};

const mesesCortos = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'set', 'oct', 'nov', 'dic'];
const mesCorto = periodo => {
  const m = /^(\d{1,2})\//.exec(String(periodo || ''));
  return m ? mesesCortos[Number(m[1]) - 1] || periodo : periodo;
};

function kpis(items) {
  return `<div class="report-kpis">${items.map(([etiqueta, valor]) =>
    `<div class="report-kpi"><span>${escapeHtml(etiqueta)}</span><strong>${escapeHtml(valor)}</strong></div>`).join('')}</div>`;
}

function herramientas(titulo, filas, etiqueta = 'fila(s)') {
  return `<div class="report-tools"><div class="report-tools-title"><h2>${escapeHtml(titulo)}</h2><span class="report-chip">${numero(filas)} ${etiqueta}</span></div>` +
    `<button type="button" class="button light report-csv" id="btn-csv">Descargar CSV</button></div>`;
}

function estadoVacio(titulo, texto) {
  return `<div class="report-empty"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19V9m5 10V5m5 14v-7m5 7V8" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg><h2>${escapeHtml(titulo)}</h2><p>${escapeHtml(texto)}</p></div>`;
}

const cargaReporte = `<div class="report-loading" role="status" aria-live="polite"><span class="spinner" aria-hidden="true"></span><p>Consultando datos…</p></div>`;

function graficoLineas(filas, { formato = v => numero(v), unidad = '', prefijo = '' } = {}) {
  if (!filas.length) return '';
  const ancho = 860, alto = 300, ml = 82, mr = 26, mt = 28, mb = 52;
  const iw = ancho - ml - mr, ih = alto - mt - mb;
  const valores = filas.map(f => Number(f.valor) || 0);
  const maximo = Math.max(1, ...valores);
  const minimo = Math.min(...valores);
  const paso = Math.pow(10, Math.floor(Math.log10(maximo)));
  let base = Math.max(0, Math.floor((minimo * 0.92) / paso) * paso);
  let techo = Math.ceil((maximo * 1.05) / paso) * paso;
  if (techo <= base) techo = base + paso;
  const rango = techo - base;
  const x = i => ml + (filas.length === 1 ? iw / 2 : (i * iw) / (filas.length - 1));
  const y = v => mt + ih - ((Math.max(base, Math.min(techo, v)) - base) / rango) * ih;
  const puntos = filas.map((f, i) => `${x(i).toFixed(1)},${y(Number(f.valor) || 0).toFixed(1)}`);
  const rejilla = [0, .25, .5, .75, 1].map(t => {
    const vy = mt + ih - t * ih;
    return `<line x1="${ml}" y1="${vy}" x2="${ancho - mr}" y2="${vy}" class="chart-grid"></line>` +
      `<text x="${ml - 12}" y="${vy + 4}" text-anchor="end" class="chart-axis">${escapeHtml(compacto(base + rango * t, prefijo))}</text>`;
  }).join('');
  const etiquetas = filas.map((f, i) =>
    `<text x="${x(i).toFixed(1)}" y="${alto - mb + 24}" text-anchor="middle" class="chart-axis chart-axis-x">${escapeHtml(mesCorto(f.etiqueta))}</text>`).join('');
  const nodos = filas.map((f, i) =>
    `<g class="chart-point"><title>${escapeHtml(f.etiqueta)}: ${escapeHtml(formato(f.valor))}${f.detalle ? ' · ' + escapeHtml(f.detalle) : ''}</title>` +
    `<circle cx="${x(i).toFixed(1)}" cy="${y(Number(f.valor) || 0).toFixed(1)}" r="4.5"></circle></g>`).join('');
  const area = `M ${ml} ${mt + ih} L ${puntos.join(' L ')} L ${ancho - mr} ${mt + ih} Z`;
  return `<div class="chart-frame"><svg class="chart-svg" viewBox="0 0 ${ancho} ${alto}" role="img" aria-label="Serie mensual con ${filas.length} puntos">` +
    `${rejilla}${etiquetas}<path d="${area}" class="chart-area"></path><polyline points="${puntos.join(' ')}" class="chart-line"></polyline>${nodos}</svg>` +
    `<p class="chart-caption">${escapeHtml(unidad)}</p></div>`;
}

function graficoPareto(filas, { formato = v => numero(v), prefijo = '' } = {}) {
  if (!filas.length) return '';
  const ancho = 860, alto = 340, ml = 82, mr = 58, mt = 26, mb = 92;
  const iw = ancho - ml - mr, ih = alto - mt - mb;
  const valores = filas.map(f => Number(f.Ingreso) || 0);
  const maximo = Math.max(1, ...valores);
  const paso10 = Math.pow(10, Math.floor(Math.log10(maximo)));
  const techo = Math.ceil(maximo / paso10) * paso10;
  const n = filas.length;
  const paso = iw / Math.max(1, n);
  const barra = Math.min(62, paso * 0.56);
  const xBarra = i => ml + paso * i + (paso - barra) / 2;
  const centro = i => xBarra(i) + barra / 2;
  const y = v => mt + ih - (Math.max(0, v) / techo) * ih;
  const yPct = p => mt + ih - (Math.max(0, Math.min(100, p)) / 100) * ih;
  const rejilla = [0, 25, 50, 75, 100].map(p => {
    const vy = yPct(p);
    return `<line x1="${ml}" y1="${vy}" x2="${ancho - mr}" y2="${vy}" class="chart-grid"></line>` +
      `<text x="${ml - 12}" y="${vy + 4}" text-anchor="end" class="chart-axis">${escapeHtml(compacto(techo * p / 100, prefijo))}</text>` +
      `<text x="${ancho - mr + 10}" y="${vy + 4}" class="chart-axis">${p} %</text>`;
  }).join('');
  const barras = filas.map((f, i) => {
    const valor = Number(f.Ingreso) || 0;
    const altoBarra = Math.max(2, mt + ih - y(valor));
    return `<g><title>${escapeHtml(f.Servicio)}: ${escapeHtml(formato(valor))} · ${Number(f.ParticipacionPorcentual).toFixed(2)} % del total</title>` +
      `<rect x="${xBarra(i).toFixed(1)}" y="${y(valor).toFixed(1)}" width="${barra.toFixed(1)}" height="${altoBarra.toFixed(1)}" rx="6" class="chart-bar"></rect>` +
      `<text x="${centro(i).toFixed(1)}" y="${alto - mb + 16}" text-anchor="end" transform="rotate(-22 ${centro(i).toFixed(1)} ${alto - mb + 16})" class="chart-axis chart-axis-x">${escapeHtml(cortarTexto(nombreCorto(f.Servicio), 18))}</text></g>`;
  }).join('');
  const linea = filas.map((f, i) => `${centro(i).toFixed(1)},${yPct(Number(f.ParticipacionAcumulada) || 0).toFixed(1)}`).join(' ');
  const nodos = filas.map((f, i) =>
    `<circle cx="${centro(i).toFixed(1)}" cy="${yPct(Number(f.ParticipacionAcumulada) || 0).toFixed(1)}" r="4" class="chart-dot"></circle>`).join('');
  return `<div class="chart-frame"><svg class="chart-svg" viewBox="0 0 ${ancho} ${alto}" role="img" aria-label="Pareto de ingresos por servicio con curva acumulada">` +
    `${rejilla}${barras}<polyline points="${linea}" class="chart-line chart-line-pareto"></polyline>${nodos}</svg>` +
    `<div class="chart-keys"><span><i class="key key-bar"></i>Ingreso por servicio</span><span><i class="key key-line"></i>% acumulado</span></div></div>`;
}

function graficoBarras(filas, { formato = v => String(v) } = {}) {
  if (!filas.length) return '';
  const ancho = 780, etiquetaAncho = 200, margen = 10, altoFila = 34;
  const valorAncho = Math.min(280, Math.max(120, ...filas.map(f => String(f.valorTexto ?? '').length * 6.6 + 16)));
  const barraX = etiquetaAncho + 12;
  const barraAncho = ancho - barraX - valorAncho - margen;
  const alto = filas.length * altoFila + margen * 2;
  const maximo = Math.max(1, ...filas.map(f => Math.max(Number(f.valor) || 0, Number(f.marca) || 0)));
  const filasSvg = filas.map((f, i) => {
    const valor = Number(f.valor) || 0;
    const base = margen + i * altoFila + altoFila - 10;
    const largo = Math.max(2, (valor / maximo) * barraAncho);
    const marca = Number(f.marca);
    const marcaX = (barraX + (Math.min(marca, maximo) / maximo) * barraAncho).toFixed(1);
    const marcaSvg = Number.isFinite(marca) && marca > 0
      ? `<line x1="${marcaX}" y1="${base - 22}" x2="${marcaX}" y2="${base}" class="chart-marker"></line>` : '';
    const detalle = f.detalle ? ` · ${f.detalle}` : '';
    return `<g><title>${escapeHtml(f.etiqueta)}: ${escapeHtml(formato(valor) + detalle)}</title>` +
      `<text x="${etiquetaAncho}" y="${base - 6}" text-anchor="end" class="chart-label">${escapeHtml(cortarTexto(f.corto ?? f.etiqueta, 26))}</text>` +
      `<rect x="${barraX}" y="${base - 20}" width="${barraAncho}" height="20" rx="5" class="chart-track"></rect>` +
      `<rect x="${barraX}" y="${base - 20}" width="${largo.toFixed(1)}" height="20" rx="5" class="chart-bar${f.alerta ? ' is-alert' : ''}"></rect>` +
      marcaSvg +
      `<text x="${(barraX + largo + 8).toFixed(1)}" y="${base - 6}" class="chart-value">${escapeHtml(f.valorTexto ?? formato(valor))}</text></g>`;
  }).join('');
  return `<svg class="chart-svg" viewBox="0 0 ${ancho} ${alto}" role="img" aria-label="Gráfico de barras con ${filas.length} elementos">${filasSvg}</svg>`;
}

function graficoDona(filas, { formato = v => numero(v), unidad = '' } = {}) {
  const total = filas.reduce((s, f) => s + (Number(f.valor) || 0), 0);
  if (!total) return '';
  const radio = 62, centro = 90, circunferencia = 2 * Math.PI * radio;
  let acumulado = 0;
  const arcos = filas.map((f, i) => {
    const valor = Number(f.valor) || 0;
    const largo = (valor / total) * circunferencia;
    const arco = `<circle cx="${centro}" cy="${centro}" r="${radio}" fill="none" stroke="${paletaReportes[i % paletaReportes.length]}" stroke-width="26" stroke-dasharray="${largo.toFixed(2)} ${(circunferencia - largo).toFixed(2)}" stroke-dashoffset="${(-acumulado).toFixed(2)}" transform="rotate(-90 ${centro} ${centro})"><title>${escapeHtml(f.etiqueta)}: ${escapeHtml(formato(valor))}</title></circle>`;
    acumulado += largo;
    return arco;
  }).join('');
  const leyenda = filas.map((f, i) => {
    const valor = Number(f.valor) || 0;
    const pct = total ? (valor * 100 / total).toFixed(1) : '0.0';
    return `<li><span class="chart-swatch sw${i % paletaReportes.length}"></span>` +
      `<span class="chart-legend-label">${escapeHtml(f.etiqueta)}</span>` +
      `<span class="chart-legend-value"><strong>${escapeHtml(formato(valor))}</strong><small>${pct} %</small></span></li>`;
  }).join('');
  return `<div class="chart-donut"><svg class="chart-donut-svg" viewBox="0 0 180 180" role="img" aria-label="Distribución por estado">${arcos}<text x="90" y="86" text-anchor="middle" class="chart-total">${escapeHtml(numero(total))}</text><text x="90" y="108" text-anchor="middle" class="chart-subtotal">${escapeHtml(unidad)}</text></svg><ul class="chart-legend">${leyenda}</ul></div>`;
}

function valorCsv(valor) {
  if (valor === null || valor === undefined) return '';
  const texto = String(valor);
  return /[";\r\n]/.test(texto) ? '"' + texto.replace(/"/g, '""') + '"' : texto;
}

function descargarCsv(nombre, columnas, filas) {
  const lineas = [columnas.map(c => valorCsv(c[0])).join(';')];
  filas.forEach(f => lineas.push(columnas.map(c => valorCsv(c[1](f))).join(';')));
  const blob = new Blob(['\ufeff' + lineas.join('\r\n')], { type: 'text/csv;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const enlace = document.createElement('a');
  enlace.href = url; enlace.download = nombre;
  document.body.appendChild(enlace); enlace.click(); enlace.remove();
  setTimeout(() => URL.revokeObjectURL(url), 2000);
}

async function showReportes(version) {
  page('Reportes de gestión', 'Análisis de información para toma de decisiones',
    '<span class="hint">Filtra por rango de fechas, revisa los gráficos y descarga los resultados en CSV</span>',
    `<div class="reportes">
    <section class="card report-panel report-filter" id="report-filter">
      <div class="report-filter-head">
        <div>
          <h2>Filtros del informe</h2>
          <p class="subtle">Define el periodo y los parámetros de cada reporte.</p>
        </div>
      </div>
      <div class="report-fields">
        <label class="report-field"><span>Desde</span><input type="date" name="desde"></label>
        <label class="report-field"><span>Hasta</span><input type="date" name="hasta"></label>
        <label class="report-field"><span>Top de clientes</span><input type="number" name="top" min="1" max="100" value="10"></label>
        <label class="report-field"><span>Margen de alerta (%)</span><input type="number" name="umbral" min="0" max="500" value="10" title="Porcentaje sobre el stock mínimo para marcar alerta"></label>
      </div>
      <div class="report-tabs" role="group" aria-label="Informes disponibles">
        <button type="button" class="report-tab" id="btn-ventas" aria-pressed="false"><span class="report-tab-icon">▤</span>Ventas por servicio</button>
        <button type="button" class="report-tab" id="btn-top-clientes" aria-pressed="false"><span class="report-tab-icon">★</span>Top clientes</button>
        <button type="button" class="report-tab" id="btn-rendimiento" aria-pressed="false"><span class="report-tab-icon">◎</span>Rendimiento de pedidos</button>
        <button type="button" class="report-tab" id="btn-inventario" aria-pressed="false"><span class="report-tab-icon">▦</span>Inventario y stock</button>
        <button type="button" class="report-tab" id="btn-crecimiento" aria-pressed="false"><span class="report-tab-icon">↗</span>Análisis de crecimiento</button>
        <button type="button" class="report-tab" id="btn-estacionalidad" aria-pressed="false"><span class="report-tab-icon">∿</span>Estacionalidad y proyección</button>
      </div>
    </section>
    <section class="card report-panel report-output" id="report-output" aria-live="polite">
      ${estadoVacio('Elegí un informe', 'Seleccioná uno de los reportes de arriba para ver sus gráficos y tablas.')}
    </section>
    </div>
    <p class="footer-status"></p>`);

  function getFiltros() {
    const f = $('#report-filter');
    return {
      desde: f.querySelector('[name=desde]').value || null,
      hasta: f.querySelector('[name=hasta]').value || null,
      top: parseInt(f.querySelector('[name=top]').value) || 10,
      umbral: parseInt(f.querySelector('[name=umbral]').value) || 10
    };
  }

  function marcar(boton) {
    document.querySelectorAll('#report-filter .report-tab').forEach(b => {
      const activo = b === boton;
      b.classList.toggle('is-active', activo);
      b.setAttribute('aria-pressed', activo ? 'true' : 'false');
    });
  }

  async function cargar(endpoint, renderFn, boton) {
    const box = $('#report-output');
    marcar(boton);
    box.innerHTML = cargaReporte;
    try {
      const filtros = getFiltros();
      const params = new URLSearchParams();
      if (filtros.desde) params.set('desde', filtros.desde);
      if (filtros.hasta) params.set('hasta', filtros.hasta);
      if (endpoint.includes('top-clientes')) params.set('top', filtros.top);
      if (endpoint.includes('inventario')) params.set('umbral', filtros.umbral);
      const result = await request(endpoint + '?' + params.toString());
      if (version !== state.routeVersion) return;
      recordConnection(result);
      $('#page-error').hidden = true;
      const vista = renderFn(result.rows);
      const rango = [filtros.desde, filtros.hasta].filter(Boolean).join('_') || new Date().toISOString().slice(0, 10);
      box.innerHTML = vista.filas.length
        ? herramientas(vista.titulo, vista.filas.length) + vista.html
        : vista.html;
      const btnCsv = $('#btn-csv');
      if (btnCsv) btnCsv.onclick = () => descargarCsv(`${vista.nombre}_${rango}.csv`, vista.columnas, vista.filas);
    } catch (e) {
      if (version === state.routeVersion) displayError(e.message, $('#page-error'));
      box.innerHTML = estadoVacio('No se pudo cargar el informe', 'Revisá el rango de fechas e intentá de nuevo.');
    }
  }

  function tablaVentas(rows) {
    const columnas = [['Servicio', r => r.Servicio], ['Categoría', r => r.Categoria], ['Precio unitario', r => r.PrecioUnitario], ['Cantidad vendida', r => r.TotalCantidadVendida], ['Ingreso total', r => r.IngresoTotalGenerado], ['Pedidos', r => r.TotalPedidosDistintos]];
    const vista = { titulo: 'Ventas por servicio', nombre: 'LavaFacil_ventas_por_servicio', filas: rows, columnas, html: '' };
    if (!rows.length) { vista.html = estadoVacio('Sin ventas en el periodo', 'Probá con otro rango de fechas.'); return vista; }
    const totalIngresos = rows.reduce((s, r) => s + Number(r.IngresoTotalGenerado), 0);
    const totalCant = rows.reduce((s, r) => s + Number(r.TotalCantidadVendida), 0);
    const top = [...rows].sort((a, b) => Number(b.IngresoTotalGenerado) - Number(a.IngresoTotalGenerado)).slice(0, 8);
    const pct = r => totalIngresos ? (Number(r.IngresoTotalGenerado) * 100 / totalIngresos).toFixed(1) : '0.0';
    vista.html =
      `<div class="report-chart-panel">${graficoBarras(top.map(r => ({ etiqueta: r.Servicio, corto: nombreCorto(r.Servicio), valor: Number(r.IngresoTotalGenerado), detalle: `${pct(r)} % del ingreso` })), { formato: v => currency(v) })}</div>` +
      kpis([['Servicios', numero(rows.length)], ['Cantidad vendida', totalCant.toLocaleString('es-CR', { maximumFractionDigits: 2 })], ['Ingreso total', currency(totalIngresos)]]) +
      `<div class="report-table"><table><thead><tr><th>Servicio</th><th>Categoría</th><th class="num">Precio unit.</th><th class="num">Cant. vendida</th><th class="num">Ingreso total</th><th class="num">% ingreso</th><th class="num">Pedidos</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td class="name-cell">${escapeHtml(r.Servicio)}</td><td>${escapeHtml(r.Categoria)}</td><td class="num">${currency(r.PrecioUnitario)}</td><td class="num">${Number(r.TotalCantidadVendida).toFixed(2)}</td><td class="num price">${currency(r.IngresoTotalGenerado)}</td><td class="num">${pct(r)} %</td><td class="num">${numero(r.TotalPedidosDistintos)}</td></tr>`).join('') +
      '</tbody></table></div>';
    return vista;
  }

  function tablaTopClientes(rows) {
    const columnas = [['Cliente', r => r.NombreCompleto], ['Cédula', r => r.Cedula], ['Teléfono', r => r.Telefono], ['Email', r => r.Email], ['Pedidos', r => r.TotalPedidosRealizados], ['Monto total', r => r.MontoTotalGastado], ['Último pedido', r => r.FechaUltimoPedido]];
    const vista = { titulo: 'Top clientes', nombre: 'LavaFacil_top_clientes', filas: rows, columnas, html: '' };
    if (!rows.length) { vista.html = estadoVacio('Sin clientes en el periodo', 'Probá con otro rango de fechas.'); return vista; }
    const totalGastado = rows.reduce((s, r) => s + Number(r.MontoTotalGastado), 0);
    const totalPedidos = rows.reduce((s, r) => s + Number(r.TotalPedidosRealizados), 0);
    const top = [...rows].sort((a, b) => Number(b.MontoTotalGastado) - Number(a.MontoTotalGastado)).slice(0, 10);
    const pct = r => totalGastado ? (Number(r.MontoTotalGastado) * 100 / totalGastado).toFixed(1) : '0.0';
    vista.html =
      `<div class="report-chart-panel">${graficoBarras(top.map(r => ({ etiqueta: r.NombreCompleto, valor: Number(r.MontoTotalGastado), detalle: `${r.TotalPedidosRealizados} pedidos · ${pct(r)} % del gasto` })), { formato: v => currency(v) })}</div>` +
      kpis([['Clientes', numero(rows.length)], ['Pedidos', numero(totalPedidos)], ['Gasto total', currency(totalGastado)], ['Ticket promedio', currency(totalPedidos ? totalGastado / totalPedidos : 0)]]) +
      `<div class="report-table"><table><thead><tr><th>Cliente</th><th>Cédula</th><th>Teléfono</th><th>Email</th><th class="num">Pedidos</th><th class="num">Monto total</th><th class="num">% gasto</th><th>Último pedido</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td class="name-cell">${escapeHtml(r.NombreCompleto)}</td><td>${escapeHtml(r.Cedula)}</td><td>${escapeHtml(r.Telefono)}</td><td>${escapeHtml(r.Email)}</td><td class="num">${numero(r.TotalPedidosRealizados)}</td><td class="num price">${currency(r.MontoTotalGastado)}</td><td class="num">${pct(r)} %</td><td class="num">${dateText(r.FechaUltimoPedido)}</td></tr>`).join('') +
      '</tbody></table></div>';
    return vista;
  }

  function tablaRendimiento(rows) {
    const columnas = [['Estado', r => r.Estado], ['Pedidos', r => r.CantidadPedidos], ['Valor total', r => r.ValorTotalPedidos], ['Promedio', r => r.PromedioValorPedido], ['Primer pedido', r => r.PrimerPedidoEnRango], ['Último pedido', r => r.UltimoPedidoEnRango]];
    const vista = { titulo: 'Rendimiento de pedidos', nombre: 'LavaFacil_rendimiento_pedidos', filas: rows, columnas, html: '' };
    if (!rows.length) { vista.html = estadoVacio('Sin pedidos en el periodo', 'Probá con otro rango de fechas.'); return vista; }
    const totalPedidos = rows.reduce((s, r) => s + Number(r.CantidadPedidos), 0);
    const totalValor = rows.reduce((s, r) => s + Number(r.ValorTotalPedidos), 0);
    const orden = [...rows].sort((a, b) => Number(b.CantidadPedidos) - Number(a.CantidadPedidos));
    vista.html =
      `<div class="report-chart-panel">${graficoDona(orden.map(r => ({ etiqueta: r.Estado, valor: Number(r.CantidadPedidos) })), { formato: v => numero(v), unidad: 'pedidos' })}</div>` +
      kpis([['Estados', numero(rows.length)], ['Pedidos', numero(totalPedidos)], ['Valor total', currency(totalValor)], ['Ticket promedio', currency(totalPedidos ? totalValor / totalPedidos : 0)]]) +
      `<div class="report-table"><table><thead><tr><th>Estado</th><th class="num">Pedidos</th><th class="num">% pedidos</th><th class="num">Valor total</th><th class="num">Promedio</th><th>Primer pedido</th><th>Último pedido</th></tr></thead><tbody>` +
      rows.map(r => {
        const pct = totalPedidos ? (Number(r.CantidadPedidos) * 100 / totalPedidos).toFixed(1) : '0.0';
        return `<tr><td><span class="badge ${escapeHtml(r.Estado)}">${escapeHtml(r.Estado)}</span></td><td class="num">${numero(r.CantidadPedidos)}</td><td class="num">${pct} %</td><td class="num price">${currency(r.ValorTotalPedidos)}</td><td class="num">${currency(r.PromedioValorPedido)}</td><td class="num">${dateText(r.PrimerPedidoEnRango)}</td><td class="num">${dateText(r.UltimoPedidoEnRango)}</td></tr>`;
      }).join('') +
      '</tbody></table></div>';
    return vista;
  }

  function tablaInventario(rows) {
    const columnas = [['Insumo', r => r.Insumo], ['Stock actual', r => r.StockActual], ['Unidad', r => r.UnidadMedida], ['Stock mínimo', r => r.StockMinimo], ['Actualizado', r => r.FechaActualizacion], ['Estado', r => r.EstadoStock]];
    const vista = { titulo: 'Inventario y stock', nombre: 'LavaFacil_inventario_stock', filas: rows, columnas, html: '' };
    if (!rows.length) { vista.html = estadoVacio('Sin insumos registrados', 'Cargá insumos desde Administración para ver este informe.'); return vista; }
    const alertas = rows.filter(r => r.EstadoStock.includes('ALERTA'));
    const coberturaDe = r => {
      const actual = Number(r.StockActual) || 0;
      const minimo = Number(r.StockMinimo) || 0;
      return minimo > 0 ? actual * 100 / minimo : (actual > 0 ? 100 : 0);
    };
    const filasTabla = [...rows].sort((a, b) => coberturaDe(a) - coberturaDe(b));
    const pctAlerta = rows.length ? (alertas.length * 100 / rows.length) : 0;
    columnas.push(['Cobertura %', r => Number(r.StockMinimo) > 0 ? (Number(r.StockActual) * 100 / Number(r.StockMinimo)).toFixed(1) : '']);

    const tarjetas = alertas.length ? alertas.map(r => {
      const actual = Number(r.StockActual) || 0;
      const minimo = Number(r.StockMinimo) || 0;
      const cobertura = coberturaDe(r);
      const faltan = Math.max(0, minimo - actual);
      return `<article class="stock-alert">
        <div class="stock-alert-head"><span class="badge danger">Reponer</span></div>
        <h3>${escapeHtml(r.Insumo)}</h3>
        <div class="stock-alert-figures">
          <div><span>Actual</span><strong>${actual.toFixed(2)} ${escapeHtml(r.UnidadMedida)}</strong></div>
          <div><span>Mínimo</span><strong>${minimo.toFixed(2)} ${escapeHtml(r.UnidadMedida)}</strong></div>
          <div><span>Faltan</span><strong>${faltan.toFixed(2)} ${escapeHtml(r.UnidadMedida)}</strong></div>
        </div>
        <progress max="100" value="${Math.min(100, cobertura).toFixed(0)}"></progress>
        <p class="stock-alert-note">Cobertura del ${cobertura.toFixed(0)} % del mínimo</p>
      </article>`;
    }).join('') : `<div class="stock-ok-card"><strong>Todo el inventario está sobre el mínimo.</strong><p>No hay insumos dentro del margen de alerta.</p></div>`;

    vista.html =
      `<div class="report-chart-panel stock-panel">
        <div class="stock-health">
          <div class="stock-health-text"><span><strong>${numero(alertas.length)}</strong> de ${numero(rows.length)} insumos requieren reposición</span><span>${pctAlerta.toFixed(0)} % del inventario</span></div>
          <svg class="stock-healthbar" viewBox="0 0 100 8" preserveAspectRatio="none" role="img" aria-label="${numero(alertas.length)} insumos en alerta de ${numero(rows.length)}">
            <rect width="100" height="8" rx="4" class="stock-healthbar-bg"></rect>
            ${alertas.length ? `<rect width="${Math.max(1, pctAlerta).toFixed(2)}" height="8" rx="4" class="stock-healthbar-alert"></rect>` : ''}
          </svg>
        </div>
        <h3 class="stock-panel-title">Reposición prioritaria</h3>
        <div class="stock-alert-grid">${tarjetas}</div>
      </div>` +
      kpis([['Insumos', numero(rows.length)], ['En alerta', numero(alertas.length)], ['Óptimos', numero(rows.length - alertas.length)]]) +
      `<div class="report-table"><table><thead><tr><th>Insumo</th><th class="num">Stock actual</th><th>Unidad</th><th class="num">Stock mínimo</th><th class="num">Cobertura</th><th>Actualizado</th><th>Estado</th></tr></thead><tbody>` +
      filasTabla.map(r => {
        const alerta = r.EstadoStock.includes('ALERTA');
        const cobertura = coberturaDe(r);
        return `<tr><td class="name-cell">${escapeHtml(r.Insumo)}</td><td class="num">${Number(r.StockActual).toFixed(2)}</td><td>${escapeHtml(r.UnidadMedida)}</td><td class="num">${Number(r.StockMinimo).toFixed(2)}</td><td class="num"><span class="coverage ${alerta ? 'is-alert' : 'is-ok'}"><progress max="100" value="${Math.min(100, cobertura).toFixed(0)}"></progress><span>${Number(r.StockMinimo) > 0 ? cobertura.toFixed(0) + ' %' : '—'}</span></span></td><td class="num">${dateText(r.FechaActualizacion)}</td><td><span class="badge ${alerta ? 'danger' : ''}">${escapeHtml(r.EstadoStock)}</span></td></tr>`;
      }).join('') +
      '</tbody></table></div>';
    return vista;
  }

  $('#btn-ventas').onclick = e => cargar('reportes/ventas', tablaVentas, e.currentTarget);
  $('#btn-top-clientes').onclick = e => cargar('reportes/top-clientes', tablaTopClientes, e.currentTarget);
  $('#btn-rendimiento').onclick = e => cargar('reportes/rendimiento-pedidos', tablaRendimiento, e.currentTarget);
  $('#btn-inventario').onclick = e => cargar('reportes/inventario', tablaInventario, e.currentTarget);

  /* --- Reporte 5: Análisis de crecimiento (3 consultas analíticas) --- */
  function tablaCrecimiento(rows) {
    const columnas = [['Periodo', r => r.Periodo], ['Pedidos', r => r.Pedidos], ['Clientes', r => r.Clientes], ['Ingresos', r => r.Ingresos], ['Ticket promedio', r => r.TicketPromedio], ['Mes anterior', r => r.IngresosMesAnterior], ['Variación %', r => r.VariacionPorcentual], ['Acumulado', r => r.IngresoAcumulado]];
    const vista = { titulo: 'Crecimiento mensual', nombre: 'LavaFacil_crecimiento_mensual', filas: rows, columnas, html: '' };
    if (!rows.length) { vista.html = estadoVacio('Sin datos de crecimiento', 'Probá con otro rango de fechas.'); return vista; }
    const totales = rows.reduce((s, r) => s + Number(r.Ingresos), 0);
    const totalPedidos = rows.reduce((s, r) => s + Number(r.Pedidos), 0);
    const mejor = rows.reduce((a, b) => (Number(b.VariacionPorcentual) || 0) > (Number(a.VariacionPorcentual) || 0) ? b : a, rows[0]);
    const peor = rows.reduce((a, b) => (Number(b.VariacionPorcentual) || 0) < (Number(a.VariacionPorcentual) || 0) ? b : a, rows[0]);
    vista.html =
      `<div class="report-chart-panel">${graficoLineas(rows.map(r => ({
        etiqueta: r.Periodo,
        valor: Number(r.Ingresos),
        detalle: r.VariacionPorcentual === null ? 'primer mes' : `${Number(r.VariacionPorcentual).toFixed(2)} % vs mes anterior`
      })), { formato: v => currency(v), prefijo: '₡', unidad: 'Ingresos mensuales del periodo' })}</div>` +
      kpis([['Meses', numero(rows.length)], ['Pedidos', numero(totalPedidos)], ['Ingreso acumulado', currency(totales)], ['Ticket promedio', currency(totalPedidos ? totales / totalPedidos : 0)], ['Mejor mes', `${mejor.Periodo} · ${Number(mejor.VariacionPorcentual || 0).toFixed(1)} %`], ['Peor mes', `${peor.Periodo} · ${Number(peor.VariacionPorcentual || 0).toFixed(1)} %`]]) +
      `<div class="report-table"><table><thead><tr><th>Periodo</th><th class="num">Pedidos</th><th class="num">Clientes</th><th class="num">Ingresos</th><th class="num">Ticket prom.</th><th class="num">Mes anterior</th><th class="num">Variación</th><th class="num">Acumulado</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td class="name-cell">${escapeHtml(r.Periodo)}</td><td class="num">${numero(r.Pedidos)}</td><td class="num">${numero(r.Clientes)}</td><td class="num price">${currency(r.Ingresos)}</td><td class="num">${currency(r.TicketPromedio)}</td><td class="num">${r.IngresosMesAnterior === null ? '—' : currency(r.IngresosMesAnterior)}</td><td class="num ${Number(r.VariacionPorcentual) < 0 ? 'neg' : Number(r.VariacionPorcentual) > 0 ? 'pos' : ''}">${r.VariacionPorcentual === null ? '—' : `${Number(r.VariacionPorcentual).toFixed(2)} %`}</td><td class="num">${currency(r.IngresoAcumulado)}</td></tr>`).join('') +
      '</tbody></table></div>';
    return vista;
  }

  function bloqueParticipacion(rows) {
    if (!rows.length) return '<section class="report-extra-block">' + estadoVacio('Sin servicios vendidos', 'No hay ingresos por servicio en el rango seleccionado.') + '</section>';
    const ordenadas = [...rows].sort((a, b) => Number(a.Posicion) - Number(b.Posicion));
    const corte = ordenadas.find(r => Number(r.ParticipacionAcumulada) >= 80);
    return `<section class="report-extra-block"><div class="report-extra-head"><h3>Participación por servicio (Pareto)</h3>` +
      `<p class="subtle">${corte ? `El ${Number(corte.ParticipacionAcumulada).toFixed(1)} % del ingreso se explica con ${corte.Posicion} servicio(s).` : 'Todos los servicios participan del ingreso.'}</p></div>` +
      `<div class="report-chart-panel">${graficoPareto(ordenadas, { formato: v => currency(v), prefijo: '₡' })}</div>` +
      `<div class="report-table"><table><thead><tr><th class="num">#</th><th>Servicio</th><th class="num">Cantidad</th><th class="num">Ingreso</th><th class="num">Pedidos</th><th class="num">% part.</th><th class="num">% acum.</th></tr></thead><tbody>` +
      ordenadas.map(r => `<tr><td class="num">${r.Posicion}</td><td class="name-cell">${escapeHtml(r.Servicio)}</td><td class="num">${Number(r.CantidadVendida).toFixed(2)}</td><td class="num price">${currency(r.Ingreso)}</td><td class="num">${numero(r.Pedidos)}</td><td class="num">${Number(r.ParticipacionPorcentual).toFixed(2)} %</td><td class="num">${Number(r.ParticipacionAcumulada).toFixed(2)} %</td></tr>`).join('') +
      '</tbody></table></div></section>';
  }

  function bloqueReincidencia(rows) {
    if (!rows.length) return '<section class="report-extra-block">' + estadoVacio('Sin clientes', 'No hay clientes con pedidos en el rango seleccionado.') + '</section>';
    const vuelven = rows.filter(r => r.Segmento !== 'Una sola compra').reduce((s, r) => s + Number(r.Clientes), 0);
    const total = rows.reduce((s, r) => s + Number(r.Clientes), 0);
    const orden = [...rows].sort((a, b) => Number(b.Clientes) - Number(a.Clientes));
    return `<section class="report-extra-block"><div class="report-extra-head"><h3>Reincidencia de clientes</h3>` +
      `<p class="subtle">${numero(vuelven)} de ${numero(total)} clientes volvieron (${total ? (vuelven * 100 / total).toFixed(1) : '0'} %).</p></div>` +
      `<div class="report-chart-panel">${graficoDona(orden.map(r => ({ etiqueta: r.Segmento, valor: Number(r.Clientes) })), { formato: v => numero(v), unidad: 'clientes' })}</div>` +
      `<div class="report-table"><table><thead><tr><th>Segmento</th><th class="num">Clientes</th><th class="num">% cartera</th><th class="num">Pedidos</th><th class="num">Gasto total</th><th class="num">Ticket prom.</th><th class="num">Gasto prom./cliente</th><th class="num">Días entre pedidos</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td><span class="badge">${escapeHtml(r.Segmento)}</span></td><td class="num">${numero(r.Clientes)}</td><td class="num">${Number(r.PorcentajeClientes).toFixed(2)} %</td><td class="num">${numero(r.Pedidos)}</td><td class="num price">${currency(r.GastoTotal)}</td><td class="num">${currency(r.TicketPromedio)}</td><td class="num">${currency(r.GastoPromedioPorCliente)}</td><td class="num">${Number(r.DiasPromedioEntrePedidos).toFixed(1)}</td></tr>`).join('') +
      '</tbody></table></div></section>';
  }

  async function cargarCrecimiento(boton) {
    const box = $('#report-output');
    marcar(boton);
    box.innerHTML = cargaReporte;
    try {
      const filtros = getFiltros();
      const params = new URLSearchParams();
      if (filtros.desde) params.set('desde', filtros.desde);
      if (filtros.hasta) params.set('hasta', filtros.hasta);
      const q = params.toString();
      const [mensual, participacion, reincidencia] = await Promise.all([
        request('reportes/crecimiento-mensual?' + q),
        request('reportes/participacion-servicios?' + q),
        request('reportes/reincidencia-clientes?' + q)
      ]);
      if (version !== state.routeVersion) return;
      recordConnection(mensual);
      $('#page-error').hidden = true;
      const vista = tablaCrecimiento(mensual.rows);
      const rango = [filtros.desde, filtros.hasta].filter(Boolean).join('_') || new Date().toISOString().slice(0, 10);
      box.innerHTML = herramientas('Análisis de crecimiento', vista.filas.length, 'mes(es)') +
        vista.html +
        `<div class="report-extra">${bloqueParticipacion(participacion.rows)}${bloqueReincidencia(reincidencia.rows)}</div>`;
      const btnCsv = $('#btn-csv');
      if (btnCsv) btnCsv.onclick = () => descargarCsv(`${vista.nombre}_${rango}.csv`, vista.columnas, vista.filas);
    } catch (e) {
      if (version === state.routeVersion) displayError(e.message, $('#page-error'));
      box.innerHTML = estadoVacio('No se pudo cargar el análisis', 'Revisá el rango de fechas e intentá de nuevo.');
    }
  }

  $('#btn-crecimiento').onclick = e => cargarCrecimiento(e.currentTarget);

  /* --- Reporte 6: Estacionalidad y proyección (3 consultas analíticas) --- */
  function bloqueEstacionalidad(rows) {
    const columnas = [['Periodo', r => r.Periodo], ['Pedidos', r => r.Pedidos], ['Ingresos', r => r.Ingresos], ['Prom. móvil 3m', r => r.PromedioMovil3Meses], ['Año anterior', r => r.IngresosAnioAnterior], ['Var. interanual %', r => r.VariacionInteranualPorcentual], ['Percentil', r => r.Percentil], ['Intensidad', r => r.Intensidad]];
    const vista = { titulo: 'Estacionalidad mensual', nombre: 'LavaFacil_estacionalidad_mensual', filas: rows, columnas, html: '' };
    if (!rows.length) { vista.html = estadoVacio('Sin meses en el periodo', 'Probá con otro rango de fechas.'); return vista; }
    const picos = rows.filter(r => r.Intensidad === 'PICO');
    const totalIngresos = rows.reduce((s, r) => s + Number(r.Ingresos), 0);
    const conDatos = rows.filter(r => r.Pedidos > 0);
    const mejor = conDatos.length ? conDatos.reduce((a, b) => Number(b.Ingresos) > Number(a.Ingresos) ? b : a, conDatos[0]) : null;
    vista.html =
      `<div class="report-chart-panel">${graficoLineas(rows.map(r => ({
        etiqueta: r.Periodo,
        valor: Number(r.Ingresos),
        detalle: `${r.Pedidos} pedidos · ${r.Intensidad}${r.VariacionInteranualPorcentual === null ? '' : ` · ${Number(r.VariacionInteranualPorcentual).toFixed(1)} % interanual`}`
      })), { formato: v => currency(v), prefijo: '₡', unidad: 'Ingresos por mes (calendario continuo, sin huecos)' })}</div>` +
      kpis([['Meses', numero(rows.length)], ['Ingreso total', currency(totalIngresos)], ['Mejor mes', mejor ? `${mejor.Periodo} · ${currency(mejor.Ingresos)}` : '—'], ['Meses PICO', numero(picos.length)]]) +
      `<div class="report-table"><table><thead><tr><th>Periodo</th><th class="num">Pedidos</th><th class="num">Ingresos</th><th class="num">Prom. móvil 3m</th><th class="num">Año anterior</th><th class="num">Var. interanual</th><th class="num">Percentil</th><th>Intensidad</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td class="name-cell">${escapeHtml(r.Periodo)}</td><td class="num">${numero(r.Pedidos)}</td><td class="num price">${currency(r.Ingresos)}</td><td class="num">${currency(r.PromedioMovil3Meses)}</td><td class="num">${r.IngresosAnioAnterior === null ? '—' : currency(r.IngresosAnioAnterior)}</td><td class="num ${Number(r.VariacionInteranualPorcentual) < 0 ? 'neg' : Number(r.VariacionInteranualPorcentual) > 0 ? 'pos' : ''}">${r.VariacionInteranualPorcentual === null ? '—' : `${Number(r.VariacionInteranualPorcentual).toFixed(2)} %`}</td><td class="num">${Number(r.Percentil).toFixed(1)}</td><td><span class="badge ${r.Intensidad === 'PICO' ? 'danger' : ''}">${escapeHtml(r.Intensidad)}</span></td></tr>`).join('') +
      '</tbody></table></div>';
    return vista;
  }

  function bloqueProyeccion(rows) {
    if (!rows.length) return '<section class="report-extra-block"><div class="report-extra-head"><h3>Proyección de tendencia</h3></div>' + estadoVacio('Sin histórico', 'No hay meses con datos para proyectar.') + '</section>';
    const reales = rows.filter(r => r.Tipo === 'REAL');
    const proyectados = rows.filter(r => r.Tipo === 'PROYECTADO');
    if (!reales.length) return '<section class="report-extra-block"><div class="report-extra-head"><h3>Proyección de tendencia</h3></div>' + estadoVacio('Sin histórico', 'No hay meses con datos para proyectar.') + '</section>';
    const pend = Number(reales[0].PendienteMensual);
    const r2 = reales[0].Rcuadrado;
    const totalProy = proyectados.reduce((s, r) => s + Number(r.IngresosAjustados), 0);
    return `<section class="report-extra-block"><div class="report-extra-head"><h3>Proyección por regresión lineal (mínimos cuadrados en SQL)</h3>` +
      `<p class="subtle">Pendiente ${pend.toFixed(0)} ${pend >= 0 ? '₡/mes ↑' : '₡/mes ↓'} · R² ${r2 === null || r2 === undefined ? '—' : Number(r2).toFixed(3)} · Próximos ${proyectados.length} meses: ${currency(totalProy)}</p></div>` +
      `<div class="report-chart-panel">${graficoLineas(rows.map(r => ({
        etiqueta: r.Periodo,
        valor: Number(r.IngresosAjustados),
        detalle: r.Tipo === 'REAL' ? `real ${currency(r.Ingresos ?? 0)}` : 'mes proyectado'
      })), { formato: v => currency(v), prefijo: '₡', unidad: 'Ajuste y proyección de ingresos (₡)' })}</div>` +
      `<div class="report-table"><table><thead><tr><th>Periodo</th><th>Tipo</th><th class="num">Ingresos reales</th><th class="num">Ajuste / Proyección</th><th class="num">Pendiente</th><th class="num">R²</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td class="name-cell">${escapeHtml(r.Periodo)}</td><td><span class="badge ${r.Tipo === 'PROYECTADO' ? 'danger' : ''}">${escapeHtml(r.Tipo)}</span></td><td class="num">${r.Ingresos === null ? '—' : currency(r.Ingresos)}</td><td class="num price">${currency(r.IngresosAjustados)}</td><td class="num">${Number(r.PendienteMensual).toFixed(0)}</td><td class="num">${r.Rcuadrado === null ? '—' : Number(r.Rcuadrado).toFixed(4)}</td></tr>`).join('') +
      '</tbody></table></div></section>';
  }

  function bloqueDistribucionSemana(rows) {
    if (!rows.length) return '<section class="report-extra-block"><div class="report-extra-head"><h3>Distribución semanal</h3></div>' + estadoVacio('Sin pedidos', 'No hay pedidos en el rango seleccionado.') + '</section>';
    const totalPedidos = rows.reduce((s, r) => s + Number(r.Pedidos), 0);
    const picoDia = [...rows].sort((a, b) => Number(b.Pedidos) - Number(a.Pedidos))[0];
    return `<section class="report-extra-block"><div class="report-extra-head"><h3>Distribución día × franja horaria (pivote condicional + NTILE)</h3>` +
      `<p class="subtle">Día pico: ${escapeHtml(picoDia.DiaSemana)} con ${numero(picoDia.Pedidos)} pedidos · Franjas: madrugada 0–6, mañana 6–12, tarde 12–18, noche 18–24.</p></div>` +
      `<div class="report-chart-panel">${graficoBarras(rows.map(r => ({
        etiqueta: r.DiaSemana,
        corto: r.DiaSemana,
        valor: Number(r.Pedidos),
        detalle: `M ${r.Madrugada} · Ma ${r.Manana} · T ${r.Tarde} · N ${r.Noche} · ${r.Clasificacion}`
      })), { formato: v => numero(v) })}</div>` +
      `<div class="report-table"><table><thead><tr><th>Día</th><th class="num">Madrugada</th><th class="num">Mañana</th><th class="num">Tarde</th><th class="num">Noche</th><th class="num">Pedidos</th><th class="num">Ingresos</th><th class="num">Ticket prom.</th><th class="num">Puesto</th><th>Clasificación</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td class="name-cell">${escapeHtml(r.DiaSemana)}</td><td class="num">${r.Madrugada}</td><td class="num">${r.Manana}</td><td class="num">${r.Tarde}</td><td class="num">${r.Noche}</td><td class="num">${numero(r.Pedidos)}</td><td class="num price">${currency(r.Ingresos)}</td><td class="num">${currency(r.TicketPromedio)}</td><td class="num">${r.PuestoVolumen}</td><td><span class="badge">${escapeHtml(r.Clasificacion)}</span></td></tr>`).join('') +
      '</tbody></table></div></section>';
  }

  async function cargarEstacionalidad(boton) {
    const box = $('#report-output');
    marcar(boton);
    box.innerHTML = cargaReporte;
    try {
      const filtros = getFiltros();
      const params = new URLSearchParams();
      if (filtros.desde) params.set('desde', filtros.desde);
      if (filtros.hasta) params.set('hasta', filtros.hasta);
      const q = params.toString();
      const [estacionalidad, proyeccion, distribucion] = await Promise.all([
        request('reportes/estacionalidad?' + q),
        request('reportes/proyeccion?meses=3&' + q),
        request('reportes/distribucion-semanal?' + q)
      ]);
      if (version !== state.routeVersion) return;
      recordConnection(estacionalidad);
      $('#page-error').hidden = true;
      const vista = bloqueEstacionalidad(estacionalidad.rows);
      const rango = [filtros.desde, filtros.hasta].filter(Boolean).join('_') || new Date().toISOString().slice(0, 10);
      box.innerHTML = herramientas('Estacionalidad y proyección', vista.filas.length, 'mes(es)') +
        vista.html +
        `<div class="report-extra">${bloqueProyeccion(proyeccion.rows)}${bloqueDistribucionSemana(distribucion.rows)}</div>`;
      const btnCsv = $('#btn-csv');
      if (btnCsv) btnCsv.onclick = () => descargarCsv(`${vista.nombre}_${rango}.csv`, vista.columnas, vista.filas);
    } catch (e) {
      if (version === state.routeVersion) displayError(e.message, $('#page-error'));
      box.innerHTML = estadoVacio('No se pudo cargar el análisis', 'Verificá que el script SQL/14 esté aplicado en la base e intentá de nuevo.');
    }
  }

  $('#btn-estacionalidad').onclick = e => cargarEstacionalidad(e.currentTarget);
}

/* --- Historial de actividad por cliente (personal) --- */
async function showClientHistory(version) {
  const cliente = state.historyClient;
  if (!cliente) {
    page('Historial de cliente', 'Pedidos, pagos y recolecciones de un cliente', '<a href="#clients" class="button light">Volver a clientes</a>',
      '<section class="card"><p>Selecciona un cliente en <a href="#clients">Clientes</a> y usa el botón <strong>Historial</strong>.</p></section>');
    return;
  }
  page(`Historial de ${cliente.name}`, `Cédula ${cliente.cedula} · pedidos, pagos y recolecciones`, '<a href="#clients" class="button light">Volver a clientes</a>',
    '<section class="card" id="history-body"><p>Consultando historial…</p></section>');
  let resultados;
  try {
    resultados = await Promise.allSettled([request('orders'), request('payments'), request('collections')]);
  } catch (error) {
    if (version === state.routeVersion) { failConnection(error); $('#history-body').innerHTML = '<p>No se pudo consultar el historial. Vuelve a intentarlo.</p>'; }
    return;
  }
  if (version !== state.routeVersion) return;
  const [pedidosR, pagosR, recoleccionesR] = resultados;
  const pedidos = pedidosR.status === 'fulfilled' ? pedidosR.value.rows.filter(r => String(r.IdCliente) === String(cliente.id)) : [];
  const idsPedido = new Set(pedidos.map(r => String(r.IdPedido)));
  const pagos = pagosR.status === 'fulfilled' ? pagosR.value.rows.filter(r => idsPedido.has(String(r.IdPedido))) : [];
  const recolecciones = recoleccionesR.status === 'fulfilled' ? recoleccionesR.value.rows.filter(r => idsPedido.has(String(r.IdPedido))) : [];
  const sinAcceso = [];
  if (pagosR.status !== 'fulfilled') sinAcceso.push('pagos');
  if (recoleccionesR.status !== 'fulfilled') sinAcceso.push('recolecciones');

  const facturado = pedidos.reduce((suma, r) => suma + Number(r.Total || 0), 0);
  const pagado = pagos.filter(r => r.EstadoPago === 'Pagado').reduce((suma, r) => suma + Number(r.Monto || 0), 0);
  const stat = (etiqueta, valor) => `<section class="card stat"><p class="stat-label">${etiqueta}</p><div class="stat-line"><strong class="stat-value">${valor}</strong></div></section>`;

  const tablaPedidos = pedidos.length
    ? `<table><thead><tr><th>Pedido</th><th>Fecha</th><th>Estado</th><th>Servicios</th><th>Total</th></tr></thead><tbody>${pedidos.map(r => `<tr><td>#${r.IdPedido}</td><td>${dateText(r.FechaPedido)}</td><td><span class="badge ${r.Estado === 'Cancelado' ? 'danger' : ''}">${escapeHtml(r.Estado)}</span></td><td>${escapeHtml(r.Servicios)}</td><td class="price">${currency(r.Total)}</td></tr>`).join('')}</tbody></table>`
    : '<p class="table-empty">Este cliente no tiene pedidos registrados.</p>';

  const tablaPagos = pagos.length
    ? `<table><thead><tr><th>Pago</th><th>Fecha</th><th>Pedido</th><th>Método</th><th>Estado</th><th>Monto</th></tr></thead><tbody>${pagos.map(r => `<tr><td>#${r.IdPago}</td><td>${dateText(r.FechaPago)}</td><td>#${r.IdPedido}</td><td>${escapeHtml(r.MetodoPago)}</td><td><span class="badge ${r.EstadoPago === 'Anulado' ? 'danger' : ''}">${escapeHtml(r.EstadoPago)}</span></td><td class="price">${currency(r.Monto)}</td></tr>`).join('')}</tbody></table>`
    : `<p class="table-empty">${pagosR.status === 'fulfilled' ? 'Este cliente no tiene pagos registrados.' : 'No se pudieron consultar los pagos.'}</p>`;

  const tablaRecolecciones = recolecciones.length
    ? `<table><thead><tr><th>Recolección</th><th>Fecha</th><th>Pedido</th><th>Dirección</th><th>Estado</th></tr></thead><tbody>${recolecciones.map(r => `<tr><td>#${r.IdRecoleccion}</td><td>${dateText(r.FechaProgramada)}</td><td>#${r.IdPedido}</td><td>${escapeHtml(r.Direccion)}</td><td><span class="badge ${r.Estado === 'Cancelada' ? 'danger' : ''}">${escapeHtml(r.Estado)}</span></td></tr>`).join('')}</tbody></table>`
    : `<p class="table-empty">${recoleccionesR.status === 'fulfilled' ? 'Este cliente no tiene recolecciones registradas.' : 'No se pudieron consultar las recolecciones.'}</p>`;

  $('#history-body').outerHTML = `
    <div class="stats">${stat('Pedidos', pedidos.length)}${stat('Facturado', currency(facturado))}${stat('Pagado', currency(pagado))}${stat('Recolecciones', recolecciones.length)}</div>
    <section class="card table-card"><h2>Pedidos</h2>${tablaPedidos}</section>
    <section class="card table-card section-gap"><h2>Pagos</h2>${tablaPagos}</section>
    <section class="card table-card section-gap"><h2>Recolecciones</h2>${tablaRecolecciones}</section>
    ${sinAcceso.length ? `<p class="subtle">No se pudieron consultar: ${sinAcceso.join(' y ')}.</p>` : ''}
    <p class="footer-status"></p>`;
}
