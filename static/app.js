const ports=[{id:'bella',name:'Bella Vista',province:'Corrientes',river:'Río Paraná',status:'Punto de monitoreo público',cams:['Cámara Bella Vista 01','Cámara Bella Vista 02'],desc:'Registro local de referencia para visualizar el punto de vigilancia y sus cámaras publicadas.'},{id:'sanlorenzo',name:'San Lorenzo',province:'Santa Fe',river:'Río Paraná',status:'Punto de monitoreo público',cams:['Cámara San Lorenzo 01','Cámara San Lorenzo 02'],desc:'Registro local de referencia del sector portuario.'},{id:'rosario',name:'Rosario',province:'Santa Fe',river:'Río Paraná',status:'Punto de monitoreo público',cams:['Cámara Rosario 01','Cámara Rosario 02','Cámara Rosario 03'],desc:'Registro local de referencia para el sector de Rosario.'},{id:'brazo',name:'Del Guazú – Brazo Largo',province:'Entre Ríos',river:'Río Paraná',status:'Punto de monitoreo público',cams:['Cámara Del Guazú 01','Cámara Del Guazú 02'],desc:'Registro local de referencia para el corredor Del Guazú – Brazo Largo.'}];
const datasets={movilidad:{title:'Movilidad',text:'Catálogo demostrativo de datos de movilidad de Buenos Aires.',items:['tránsito','movilidad urbana','monitoreo vial','transporte']},transporte:{title:'Transporte',text:'Catálogo demostrativo de conjuntos relacionados con transporte.',items:['colectivos','líneas','paradas','recorridos']},geografia:{title:'Geografía',text:'Catálogo demostrativo de recursos geográficos.',items:['barrios','comunas','calles','puntos de interés']},camaras:{title:'Cámaras',text:'Catálogo local de referencias sobre cámaras públicas.',items:['cámaras fijas','control vehicular','ubicaciones','puntos de monitoreo']}};
const incidents=[['🔴','Accidente / emergencia','Av. Principal — registro de ejemplo'],['🟣','Incidente','Zona portuaria — registro de ejemplo'],['🟠','Reporte ciudadano','Centro — registro de ejemplo']];
const destinations=[
{name:'Obelisco',address:'Av. 9 de Julio y Corrientes, Buenos Aires',lat:-34.6037,lon:-58.3816},
{name:'Plaza de Mayo',address:'Plaza de Mayo, Buenos Aires',lat:-34.6083,lon:-58.3712},
{name:'Puerto Madero',address:'Puerto Madero, Buenos Aires',lat:-34.6119,lon:-58.3634},
{name:'Retiro',address:'Plaza San Martín, Retiro, Buenos Aires',lat:-34.5956,lon:-58.3773},
{name:'Caminito',address:'Caminito, La Boca, Buenos Aires',lat:-34.6392,lon:-58.3638},
{name:'Aeroparque',address:'Av. Costanera Rafael Obligado, Buenos Aires',lat:-34.5592,lon:-58.4156},
{name:'Rosario Monumento a la Bandera',address:'Monumento Nacional a la Bandera, Rosario',lat:-32.9468,lon:-60.6393},
{name:'Puerto de Rosario',address:'Zona portuaria, Rosario',lat:-32.9517,lon:-60.6267}
];
let routeMode='walking';
let currentLocation=null;
function esc(s){return String(s).replace(/[&<>'"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;',"'":'&#39;','"':'&quot;'}[c]))}
function init(){document.getElementById('portSelect').innerHTML=ports.map(p=>`<option value="${p.id}">${p.name} — ${p.province}</option>`).join('');document.getElementById('destinationList').innerHTML=destinations.map(d=>`<option value="${esc(d.name)}">${esc(d.address)}</option>`).join('');renderPort();renderIncidents();renderCameras();showDataset('movilidad');clock();setInterval(clock,1000);newMail();}
function renderIncidents(){document.getElementById('recentIncidents').innerHTML=incidents.map(i=>`<div class="incident"><span>${i[0]}</span><div><b>${i[1]}</b><small>${i[2]}</small></div></div>`).join('')}
function renderCameras(){const cards=[];ports.forEach(p=>p.cams.forEach((c,i)=>cards.push({name:c,port:p.name,idx:i})));document.getElementById('cameraPreview').innerHTML=cards.slice(0,6).map((c,i)=>`<button class="camera-card" onclick="selectCamera('${esc(c.name)}','${esc(c.port)}')"><div class="camera-screen"><span>NO STREAM</span><b>CAM ${String(i+1).padStart(2,'0')}</b><i>LOCAL</i></div><strong>● ${c.name}</strong><small>${c.port} • contenido descriptivo</small></button>`).join('')}
function selectCamera(cam,port){showSection('camaras');showModal(`<h2>📹 ${esc(cam)}</h2><div class="viewer"><div class="camera-screen big"><span>VISTA DEMOSTRATIVA</span><b>SIN CONEXIÓN</b><i>FUENTE PÚBLICA</i></div><p><b>Puerto:</b> ${esc(port)}</p><p>Esta V5 muestra la ficha y el espacio de visualización sin conectarse al stream ni a una API.</p><button onclick="closeModal()">VOLVER AL CATÁLOGO</button></div>`) }
function renderPort(){const p=ports.find(x=>x.id===document.getElementById('portSelect').value)||ports[0];document.getElementById('portContent').innerHTML=`<div class="port-title">⚓ ${p.name}</div><div class="muted">${p.province} • ${p.river}</div><p>${p.desc}</p><div class="cam-list">${p.cams.map((c,i)=>`<button onclick="selectCamera('${esc(c)}','${esc(p.name)}')">📹 ${c}<span>SELECCIONAR ›</span></button>`).join('')}</div>`}
function showDataset(k){const d=datasets[k];document.getElementById('datasetContent').innerHTML=`<h3>${d.title}</h3><p>${d.text}</p><div class="tag-list">${d.items.map(x=>`<span>${x}</span>`).join('')}</div><div class="local-note">Contenido de referencia incorporado localmente. No se consulta la API.</div>`}
function newMail(){const words=['nube','rio','luna','puerto','mapa','calle'];const w=words[Math.floor(Math.random()*words.length)];document.getElementById('mailAddress').textContent=`${w}${Math.floor(100+Math.random()*900)}@temp-mail.local`;document.getElementById('mailInbox').innerHTML=''}
function showMailInbox(){document.getElementById('mailInbox').innerHTML='<div class="mail-msg"><b>Buzón demo</b><p>No hay mensajes. Esta versión es una maqueta local y no se conecta a Temp-Mail.</p></div>'}
function searchLocal(){const q=document.getElementById('search').value.toLowerCase().trim();if(!q)return;const p=ports.find(x=>(x.name+' '+x.province+' '+x.cams.join(' ')).toLowerCase().includes(q));if(p){document.getElementById('portSelect').value=p.id;renderPort();showSection('puertos');showToast('Puerto encontrado: '+p.name);return}const d=Object.keys(datasets).find(k=>datasets[k].title.toLowerCase().includes(q)||datasets[k].items.some(x=>x.includes(q)));if(d){showDataset(d);showSection('datos');return}const dest=destinations.find(x=>(x.name+' '+x.address).toLowerCase().includes(q));if(dest){document.getElementById('destination').value=dest.name;showRoutePanel();showToast('Destino encontrado: '+dest.name);return}showToast('No hay coincidencias en el contenido local.')}
function showSection(id){document.querySelectorAll('.nav').forEach(b=>b.classList.remove('active'));const el=document.getElementById(id);if(el){el.scrollIntoView({behavior:'smooth',block:'nearest'});el.classList.add('focus-panel')}}
function showRoutePanel(){const el=document.getElementById('ruta');if(el){el.scrollIntoView({behavior:'smooth',block:'nearest'});el.classList.add('focus-panel');setTimeout(()=>el.classList.remove('focus-panel'),1200)}}
function showConfig(){showModal('<h2>⚙ AJUSTES LOCALES</h2><p><b>Modo:</b> contenido local</p><p><b>APIs externas:</b> desactivadas</p><p><b>Streams:</b> desactivados</p><p><b>GPS:</b> opcional, mediante el navegador</p><p><b>Rutas:</b> cálculo local demostrativo, sin mapas externos.</p>')}
function showAbout(){showModal('<h2>MIRA TU VIDA 22</h2><p>Interfaz basada en la V5 con estética inspirada en un HUD urbano de videojuego. Seleccionás puertos, cámaras, datos y rutas sin abrir APIs ni conectarte a streams.</p>')}
function showModal(html){document.body.insertAdjacentHTML('beforeend',`<div class="modal" id="modal"><div class="modal-box"><button class="close" onclick="closeModal()">×</button>${html}</div></div>`)}function closeModal(){document.getElementById('modal')?.remove()}
function showToast(t){const x=document.getElementById('toast');x.textContent=t;x.classList.add('show');setTimeout(()=>x.classList.remove('show'),2600)}
function clock(){document.getElementById('clock').textContent=new Date().toLocaleTimeString('es-AR',{hour:'2-digit',minute:'2-digit',second:'2-digit'})}
function setRouteMode(mode){routeMode=mode;document.querySelectorAll('.route-mode').forEach(b=>b.classList.toggle('active',b.dataset.mode===mode));const label={walking:'CAMINANDO',car:'AUTO',motorcycle:'MOTO'}[mode];document.getElementById('routeModeBadge').textContent=label;document.getElementById('routeHudMode').textContent=label;calculateRoute(false)}
function getMyLocation(){if(!navigator.geolocation){showToast('Este navegador no ofrece GPS local.');return}document.getElementById('gpsText').textContent='BUSCANDO…';document.getElementById('gpsStatusMap').textContent='BUSCANDO…';navigator.geolocation.getCurrentPosition(pos=>{currentLocation={lat:pos.coords.latitude,lon:pos.coords.longitude,accuracy:pos.coords.accuracy};document.getElementById('gpsText').textContent=`GPS ±${Math.round(pos.coords.accuracy)} m`;document.getElementById('gpsStatusMap').textContent='ACTIVO';document.getElementById('gpsState').textContent='ACTIVO';showToast('Ubicación actual capturada localmente.');calculateRoute(false)},err=>{document.getElementById('gpsText').textContent='MANUAL';document.getElementById('gpsStatusMap').textContent='MANUAL';showToast('No se pudo obtener la ubicación. Podés usar una ubicación manual.')},{enableHighAccuracy:true,timeout:10000,maximumAge:30000})}
function parseDestination(){const q=document.getElementById('destination').value.trim().toLowerCase();const exact=destinations.find(d=>d.name.toLowerCase()===q);if(exact)return exact;return destinations.find(d=>(d.name+' '+d.address).toLowerCase().includes(q))||null}
function haversine(a,b){const R=6371;const p=Math.PI/180;const dLat=(b.lat-a.lat)*p,dLon=(b.lon-a.lon)*p;const x=Math.sin(dLat/2)**2+Math.cos(a.lat*p)*Math.cos(b.lat*p)*Math.sin(dLon/2)**2;return 2*R*Math.asin(Math.sqrt(x))}
function bearing(a,b){const p=Math.PI/180;const y=Math.sin((b.lon-a.lon)*p)*Math.cos(b.lat*p);const x=Math.cos(a.lat*p)*Math.sin(b.lat*p)-Math.sin(a.lat*p)*Math.cos(b.lat*p)*Math.cos((b.lon-a.lon)*p);return (Math.atan2(y,x)*180/Math.PI+360)%360}
function compass(deg){return ['N','NE','E','SE','S','SO','O','NO'][Math.round(deg/45)%8]}
function getStart(){return currentLocation||{lat:-34.6037,lon:-58.3816}}
function calculateRoute(scroll=true){const dest=parseDestination();if(!dest){document.getElementById('routeResult').innerHTML='<div class="route-empty">Elegí un destino del catálogo local. También podés escribir Obelisco, Puerto Madero, Plaza de Mayo, Retiro, Caminito, Aeroparque o Rosario.</div>';return}const start=getStart();const straight=haversine(start,dest);const factor=routeMode==='walking'?1.18:routeMode==='motorcycle'?1.12:1.16;const distance=straight*factor;const deg=bearing(start,dest);const modeName={walking:'CAMINANDO',car:'AUTO',motorcycle:'MOTO'}[routeMode];const eta=routeMode==='walking'?Math.max(1,Math.round(distance/4.8*60)):routeMode==='motorcycle'?Math.max(1,Math.round(distance/32*60)):Math.max(1,Math.round(distance/38*60));const shortcut=routeMode==='walking'?'prioriza calles peatonales y diagonales':routeMode==='motorcycle'?'prioriza corredores rápidos y evita desvíos largos':'prioriza avenidas y giros simples';document.getElementById('routeResult').innerHTML=`<div class="route-main"><div class="route-destination">➤ ${esc(dest.name)}</div><div class="route-address">${esc(dest.address)}</div><div class="route-stats"><b>${distance.toFixed(1)} km</b><span>≈ ${eta} min</span><span>Rumbo ${compass(deg)}</span></div><div class="route-line"><span class="route-dot start"></span><div><b>MI UBICACIÓN</b><small>${currentLocation?'GPS actual':'Punto local de referencia'}</small></div></div><div class="route-arrow">↓</div><div class="route-line"><span class="route-dot end"></span><div><b>${esc(dest.name)}</b><small>${esc(shortcut)}</small></div></div><div class="route-steps"><b>ATAJO LOCAL RECOMENDADO</b><p>1. Avanzá hacia el ${compass(deg)} durante el primer tramo.</p><p>2. Mantené el corredor principal hasta acercarte al destino.</p><p>3. En el último tramo, elegí el acceso más corto disponible.</p></div><div class="route-note">⚠ Cálculo offline aproximado: no usa una red vial real ni garantiza calles, sentidos o tiempos de tránsito.</div></div>`;document.getElementById('routeHudDistance').textContent=distance.toFixed(1)+' km';document.getElementById('routeHudText').textContent=`➤ ${dest.name} · ${eta} min aprox.`;if(scroll)showRoutePanel()}
document.getElementById('search').addEventListener('keydown',e=>{if(e.key==='Enter')searchLocal()});document.getElementById('destination').addEventListener('keydown',e=>{if(e.key==='Enter')calculateRoute()});init();

// --- LIVE GOOGLE MAP INSIDE LOCALHOST ---
let liveWatchId=null;
function openLiveMap(){
  document.getElementById('liveMapModal').style.display='flex';
  updateGoogleMapFrame();
  startLiveLocation();
}
function closeLiveMap(){
  document.getElementById('liveMapModal').style.display='none';
  if(liveWatchId!==null){navigator.geolocation.clearWatch(liveWatchId);liveWatchId=null;}
}
function updateGoogleMapFrame(){
  const frame=document.getElementById('googleMapFrame');
  const loc=currentLocation||{lat:-34.6037,lon:-58.3816};
  const key=(window.GOOGLE_MAPS_API_KEY||'').trim();
  const heading=Math.round(window.deviceHeading ?? 0);
  if(!key){
    frame.removeAttribute('src');
    frame.srcdoc=`<div style="height:100%;display:grid;place-items:center;background:#070b12;color:#7df9ff;font:600 18px Arial;text-align:center;padding:30px"><div><div style="font-size:42px">📍</div><div>STREET VIEW EN PRIMERA PERSONA</div><p style="color:#a8b8c7;font-size:13px;font-weight:400;line-height:1.5">Google no permite incrustar la página normal de Google Maps dentro de un iframe.\nPara mostrar Street View aquí mismo en localhost necesitás una clave de Google Maps Embed API.</p><p style="color:#ff5bd6;font-size:12px">Configurala en <b>static/config.js</b>.</p></div></div>`;
    return;
  }
  const params=new URLSearchParams({
    location:`${loc.lat},${loc.lon}`,
    heading:String(heading),
    pitch:'0',
    fov:'85',
    key
  });
  frame.src=`https://www.google.com/maps/embed/v1/streetview?${params.toString()}`;
}
window.addEventListener('deviceorientation', e=>{
  if(typeof e.alpha==='number') window.deviceHeading=(360-e.alpha)%360;
});
function startLiveLocation(){
  if(!navigator.geolocation){showToast('Tu navegador no permite geolocalización.');return;}
  const label=document.getElementById('liveGpsLabel');
  label.textContent='BUSCANDO GPS…';
  const onPos=pos=>{
    currentLocation={lat:pos.coords.latitude,lon:pos.coords.longitude,accuracy:pos.coords.accuracy};
    document.getElementById('liveCoords').textContent=`${pos.coords.latitude.toFixed(6)}, ${pos.coords.longitude.toFixed(6)}`;
    document.getElementById('liveAccuracy').textContent=`Precisión aproximada: ±${Math.round(pos.coords.accuracy)} m`;
    label.textContent='GPS EN VIVO';
    document.getElementById('gpsText').textContent=`GPS ±${Math.round(pos.coords.accuracy)} m`;
    document.getElementById('gpsStatusMap').textContent='ACTIVO';
    document.getElementById('gpsState').textContent='ACTIVO';
    updateGoogleMapFrame();
    calculateRoute(false);
  };
  const onErr=err=>{label.textContent='GPS NO DISPONIBLE';showToast('No se pudo obtener la ubicación. Revisá el permiso de ubicación del navegador.');};
  if(liveWatchId!==null) navigator.geolocation.clearWatch(liveWatchId);
  liveWatchId=navigator.geolocation.watchPosition(onPos,onErr,{enableHighAccuracy:true,maximumAge:3000,timeout:15000});
}
function centerLiveMap(){updateGoogleMapFrame();showToast('Mapa centrado en tu última posición GPS.');}
function openDestinationInPanel(){closeLiveMap();showRoutePanel();calculateRoute();}
