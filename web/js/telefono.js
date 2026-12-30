// Il telefono di un giocatore di Bios: Megafauna. Entra nella stanza col QR code, vede il suo phylum
// e sceglie da qui quando è il suo turno. La mappa resta sullo schermo grande.
import { creaRete, RADICE, unisci } from './rete.js';

const VERSIONE = '__VERSIONE__';
const q = new URLSearchParams(location.search);
const app = document.getElementById('app');
const NOME_COLORE = { G: 'Verde', O: 'Arancio', B: 'Nero', W: 'Bianco' };
const PHYLUM = { G: 'Citoscheletrici', O: 'Idroscheletrici', B: 'Esoscheletrici', W: 'Endoscheletrici' };
const COL = { G: '#29a04d', O: '#ef7d22', B: '#2b2b2b', W: '#ede8de' };
const TXT = { G: '#fff', O: '#fff', B: '#fff', W: '#211f1f' };
const ORG = { R: '#e0453a', Y: '#f2c11b', G: '#6cc04a', B: '#1ea8e0', W: '#f6f6f4', P: '#8e4fa3' };
const FORME = ['arch', 'burrower', 'armored', 'swimmer', 'flyer'];
const AI_FORMA = { arch: 'Agli Archetipi', burrower: 'Agli Scavatori', armored: 'Ai Corazzati', swimmer: 'Ai Nuotatori', flyer: 'Ai Volatori' };
const FORMA_PL = { arch: 'Archetipi', burrower: 'Scavatori', armored: 'Corazzati', swimmer: 'Nuotatori', flyer: 'Volatori' };
const ESITO = { libero: 'posto libero', vince: 'vinci la contesa', perde: 'perdi la contesa' };

let rete = null, uid = '', dentro = false, stato = null, errore = '', grande = null, vista = 'gioca', forma = '';
let codice = (q.get('s') || '').toUpperCase().slice(0, 4);
let nome = '';
let MUT = {};
let inviata = -1;
try { nome = localStorage.getItem('bios_nome') || ''; } catch (e) { /* ok */ }

function el(tag, attr, figli) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attr || {})) {
    if (v === undefined || v === null || v === false) continue;
    if (k === 'testo') e.textContent = v;
    else if (k === 'tocca') e.addEventListener('click', v);
    else if (k === 'classe') e.className = v;
    else e.setAttribute(k, v === true ? '' : v);
  }
  for (const f of figli || []) if (f) e.appendChild(typeof f === 'string' ? document.createTextNode(f) : f);
  return e;
}
const imgCarta = (id, retro) => `img/carte/m${String(id).padStart(2, '0')}_${retro ? 'b' : 'f'}.webp`;
const cubo = (c, piu) => el('span', { classe: 'cubo' + (piu ? ' piu' : ''), style: `background:${ORG[c]}` });

async function entra() {
  errore = '';
  try {
    if (!Object.keys(MUT).length) {
      const d = await (await fetch('dati/carte.json?v=' + VERSIONE)).json();
      for (const m of d.mutazioni) MUT[m.id] = m;
    }
    if (!rete) { const r = creaRete(); uid = await r.init(); rete = r; }
    const h = await rete.get(`${RADICE}/${codice}/host`);
    if (!h) { errore = 'La stanza ' + codice + ' non esiste: controlla il codice sulla TV.'; disegna(); return; }
    try { localStorage.setItem('bios_nome', nome); } catch (e) { /* ok */ }
    await rete.set(`${RADICE}/${codice}/seats/${uid}`, { uid, name: nome.trim().slice(0, 14) || 'Giocatore' });
    dentro = true;
    try { if ('wakeLock' in navigator) await navigator.wakeLock.request('screen'); } catch (e) { /* ok */ }
    rete.on(`${RADICE}/${codice}/game`, (v) => {
      const j = unisci(v);
      if (!j) return;
      try { stato = JSON.parse(j); } catch (e) { return; }
      const r = stato.s?.rich;
      if (r && Number(r.g) === mio() && inviata !== stato.v) { try { navigator.vibrate?.(40); } catch (e) { /* ok */ } }
      disegna();
    });
  } catch (e) {
    errore = 'Non riesco a collegarmi: ' + (e?.message || e);
  }
  disegna();
}

function mio() {
  if (!stato?.posti) return -1;
  for (const p of stato.posti) if (p.uid === uid) return Number(p.g);
  return -1;
}

function manda(k) {
  if (!stato) return;
  inviata = stato.v;
  rete.push(`${RADICE}/${codice}/acts`, { s: uid, k: 'scelta', v: JSON.stringify({ v: stato.v, k }) });
  disegna();
}

function disegna() {
  app.innerHTML = '';
  app.appendChild(el('img', { classe: 'logo', src: 'logo.webp', alt: 'Bios: Megafauna' }));
  if (!dentro) {
    app.appendChild(el('div', { classe: 'box' }, [
      el('h1', { testo: 'Entra nella partita' }),
      el('div', { classe: 'piccolo', testo: 'La mappa e le carte si vedono sulla TV; qui scegli le tue mosse.' }),
      el('input', { id: 'cod', value: codice, placeholder: 'Codice della stanza', maxlength: 4 }),
      el('input', { id: 'nom', value: nome, placeholder: 'Il tuo nome', maxlength: 14 }),
      el('button', { classe: 'lime', testo: 'Entra', tocca: () => { codice = document.getElementById('cod').value.toUpperCase(); nome = document.getElementById('nom').value; entra(); } }),
      errore ? el('div', { classe: 'err', testo: errore }) : null]));
    return;
  }
  const g = mio();
  if (!stato || !stato.s || g < 0) {
    const posto = stato?.posti?.find((p) => p.uid === uid);
    app.appendChild(el('div', { classe: 'box' }, [el('h1', { testo: 'Sei dentro!' }), el('div', { testo: posto ? 'Aspetta che la partita cominci dalla TV.' : 'Aspetta: la TV ti assegna un phylum.' })]));
    return;
  }
  const s = stato.s;
  const p = s.giocatori[g];
  const pt = stato.punti?.[g];
  app.appendChild(el('div', { classe: 'band', style: `background:${COL[p.col]};color:${TXT[p.col]}` }, [
    el('span', { testo: `${p.nome} · ${PHYLUM[p.col]}` }), el('span', { testo: pt ? pt.totale + ' punti' : '' })]));
  app.appendChild(el('div', { classe: 'tab' }, [
    el('button', { classe: vista === 'gioca' ? 'ocra' : 'grigio', testo: 'Gioca', tocca: () => { vista = 'gioca'; disegna(); } }),
    el('button', { classe: vista === 'phylum' ? 'ocra' : 'grigio', testo: 'Il mio phylum', tocca: () => { vista = 'phylum'; disegna(); } }),
    el('button', { classe: vista === 'altri' ? 'ocra' : 'grigio', testo: 'Punti', tocca: () => { vista = 'altri'; disegna(); } })]));
  if (s.fine) {
    app.appendChild(fine(s));
  } else if (vista === 'gioca') {
    app.appendChild(turno(s, g));
  } else if (vista === 'phylum') {
    app.appendChild(phylum(s, g));
  } else {
    app.appendChild(altri(s));
  }
  const di = el('div', { classe: 'box diario' }, [el('h2', { testo: 'Ultime notizie' })]);
  di.style.background = '#2a2824'; di.style.color = '#ddd6c6';
  for (const t of (s.diario || []).slice(-6)) di.appendChild(el('div', { testo: t }));
  app.appendChild(di);
  if (grande) app.appendChild(el('div', { classe: 'grande', tocca: () => { grande = null; disegna(); } }, grande.map((src) => el('img', { src }))));
}

function turno(s, g) {
  const r = s.rich || {};
  const box = el('div', { classe: 'box' });
  if (Number(r.g) !== g) {
    const chi = s.giocatori[Number(r.g)];
    box.appendChild(el('h2', { testo: `Turno ${s.turno} · era ${s.era === 1 ? 'I' : 'II'}` }));
    box.appendChild(el('div', { testo: chi ? `Tocca a ${chi.nome}. Guarda la TV.` : 'Un momento...' }));
    box.appendChild(eventi(s));
    return box;
  }
  if (inviata === stato.v) { box.appendChild(el('div', { testo: 'Scelta inviata...' })); return box; }
  box.className = 'box turno';
  const o = r.opz || [];
  if (r.tipo === 'azione') {
    box.appendChild(el('h1', { testo: `Tocca a te: ${s.azioni} azion${s.azioni === 1 ? 'e' : 'i'}` }));
    const muta = o.map((x, k) => [x, k]).filter(([x]) => x.k === 'muta');
    if (muta.length) {
      box.appendChild(el('h2', { testo: 'Muta: prendi una carta' }));
      const perCarta = {};
      for (const [x, k] of muta) { const ch = x.r + x.i; (perCarta[ch] = perCarta[ch] || []).push([x, k]); }
      const cc = el('div', { classe: 'carte' });
      for (const ch of Object.keys(perCarta)) {
        const [x0] = perCarta[ch][0];
        const d = el('div', { classe: 'carta' }, [el('img', { src: imgCarta(x0.c), tocca: () => { grande = [imgCarta(x0.c), imgCarta(x0.c, true)]; disegna(); } }), el('div', { classe: 'costo', testo: 'costo ' + [0, 2, 4, 6, 8][x0.i] })]);
        for (const [x, k] of perCarta[ch]) d.appendChild(el('button', { classe: 'lime', testo: AI_FORMA[x.f] + (x.costo !== [0, 2, 4, 6, 8][x.i] ? ` (costo ${x.costo})` : ''), tocca: () => manda(k) }));
        cc.appendChild(d);
      }
      box.appendChild(cc);
    }
    const prom = o.map((x, k) => [x, k]).filter(([x]) => x.k === 'promuovi');
    if (prom.length) {
      box.appendChild(el('h2', { testo: 'Promuovi' }));
      for (const [x, k] of prom) {
        const od = MUT[x.c][x.o];
        box.appendChild(el('button', { classe: x.spec ? 'lime' : 'ocra', testo: (x.spec ? `Nuova specie di ${FORMA_PL[x.spec]}: ` : `Promuovi (${FORMA_PL[x.f]}): `) + `«${MUT[x.c].n}» diventa «${od.n}»`, tocca: () => manda(k) }));
      }
    }
    box.appendChild(el('h2', { testo: 'Altre azioni' }));
    o.forEach((x, k) => { if (['popola', 'neotenia', 'resuscita', 'taglia', 'medea', 'passa'].includes(x.k)) box.appendChild(el('button', { classe: x.k === 'passa' ? 'grigio' : (x.k === 'medea' ? 'medea' : ''), testo: x.t, tocca: () => manda(k) })); });
    return box;
  }
  if (r.tipo === 'disperdi') {
    const forme = [...new Set(o.map((x) => x.f))];
    if (!forme.includes(forma)) forma = forme[0];
    box.appendChild(el('h1', { testo: 'Disperdi i nuovi nati' }));
    box.appendChild(el('div', { classe: 'piccolo', testo: 'Le caselle possibili sono evidenziate anche sulla TV. Verde: posto libero, giallo: vinci la contesa, rosso: la perdi.' }));
    if (forme.length > 1) box.appendChild(el('div', { classe: 'tab' }, forme.map((f) => el('button', { classe: f === forma ? 'ocra' : 'grigio', testo: FORMA_PL[f], tocca: () => { forma = f; disegna(); } }))));
    o.forEach((x, k) => { if (x.f === forma) box.appendChild(el('button', { classe: x.esito || 'grigio', testo: x.t + (x.esito ? ' · ' + ESITO[x.esito] : ''), tocca: () => manda(k) })); });
    return box;
  }
  box.appendChild(el('h1', { testo: r.testo || 'Scegli' }));
  o.forEach((x, k) => box.appendChild(el('button', { testo: x.t, tocca: () => manda(k) })));
  return box;
}

const CLIMA = { ghiacciaia: 'Ghiacciaia', glaciale: 'Era glaciale', fresco: 'Fresco', eden: 'Eden', caldo: 'Caldo', serra: 'Serra', galoppante: 'Serra galoppante' };
const CLIMI = ['ghiacciaia', 'glaciale', 'fresco', 'fresco', 'eden', 'eden', 'eden', 'caldo', 'caldo', 'caldo', 'caldo', 'serra', 'serra', 'galoppante'];

// Carte dell'evento del turno (ET e, nel gioco Achterbahn, biosfera) e clima.
function eventi(s) {
  const d = el('div');
  const imgs = [];
  if (s.carta) imgs.push(`img/carte/et${String(s.carta).padStart(2, '0')}.webp`);
  if (s.gioco === 'achterbahn' && s.bio) imgs.push(`img/carte/bio${s.bio}.webp`);
  if (imgs.length) {
    const cc = el('div', { classe: 'carte eventi' });
    for (const src of imgs) cc.appendChild(el('div', { classe: 'carta larga' }, [el('img', { src, tocca: () => { grande = [src]; disegna(); } })]));
    d.appendChild(cc);
  }
  if (s.gioco === 'achterbahn' && s.serb) {
    const med = s.giocatori[Number(s.medea)];
    d.appendChild(el('div', { classe: 'piccolo', testo: `Clima: ${CLIMA[CLIMI[s.serb.A.length]]} · ossigeno ${s.serb.O} dischi · nuvole ${s.serb.N} · atmosfera ${s.serb.A.length}/13 · Medea: ${med ? med.nome : '-'}` }));
  }
  return d;
}

function organi(sp) {
  const r = el('div', { classe: 'riga' });
  for (const c of sp.bas) r.appendChild(cubo(c, false));
  for (const m of sp.mut) for (const c of m.piu) r.appendChild(cubo(c, true));
  if (!r.childNodes.length) r.appendChild(el('span', { classe: 'piccolo', testo: 'nessun organo' }));
  return r;
}

function conta(s, g, f) {
  let n = 0;
  for (const e of s.esagoni) for (const c of [...e.E, ...e.C]) if (Number(c.g) === g && c.f === f) n++;
  return n;
}

function phylum(s, g) {
  const p = s.giocatori[g];
  const box = el('div', { classe: 'box' });
  box.appendChild(el('div', { classe: 'piccolo', testo: `Fossili ${p.fossili} · archivio ${p.archivio.length}${p.lazzaro ? ' · LAZZARO' : ''}${s.gioco === 'achterbahn' && Number(s.medea) === g ? ' · hai MEDEA' : ''}` }));
  for (const f of FORME) {
    const sp = p.specie[f];
    if (!sp) continue;
    box.appendChild(el('h2', { testo: `${FORMA_PL[f]} · in mappa ${conta(s, g, f)}${sp.neo ? ' · nuovi nati ' + sp.neo : ''}${s.gioco === 'achterbahn' ? ' · taglia ' + (sp.taglia || 1) : ''}` }));
    box.appendChild(organi(sp));
    const cc = el('div', { classe: 'carte' });
    for (const m of sp.mut) {
      const src = imgCarta(m.c, m.p);
      const im = el('img', { src, tocca: () => { grande = [imgCarta(m.c), imgCarta(m.c, true)]; disegna(); } });
      if (m.p && m.o === 'B') im.style.transform = 'rotate(180deg)';
      cc.appendChild(el('div', { classe: 'carta' }, [im]));
    }
    box.appendChild(cc);
  }
  return box;
}

function altri(s) {
  const box = el('div', { classe: 'box' });
  s.giocatori.forEach((p, i) => {
    const pt = stato.punti?.[i] || {};
    box.appendChild(el('div', { classe: 'band', style: `background:${COL[p.col]};color:${TXT[p.col]};margin:6px 0` }, [el('span', { testo: `${p.nome} · ${PHYLUM[p.col]}` }), el('span', { testo: (pt.totale ?? 0) + ' punti' })]));
  });
  return box;
}

function fine(s) {
  const box = el('div', { classe: 'box' }, [el('h1', { testo: 'Partita finita' })]);
  for (const d of s.classifica || []) {
    const p = s.giocatori[d.g];
    box.appendChild(el('div', { classe: 'band', style: `background:${COL[p.col]};color:${TXT[p.col]};margin:6px 0` }, [el('span', { testo: p.nome }), el('span', { testo: d.totale + ' punti' })]));
  }
  return box;
}

if (codice.length === 4 && nome) entra(); else disegna();
