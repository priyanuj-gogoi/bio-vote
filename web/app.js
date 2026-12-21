(() => {
  'use strict';

  const $ = (id) => document.getElementById(id);
  const enc = encodeURIComponent;

  const LOCAL_HOSTS = new Set(['127.0.0.1', 'localhost', '[::1]', '::1']);
  const ALLOWED_PROTOCOLS = new Set(['http:', 'https:']);
  const STATION_CONTEXT_PAGES = new Set(['stations', 'voters', 'device', 'results']);
  const HARDWARE_ROLES = new Set(['super_admin', 'station_admin', 'voter_officer', 'election_officer']);
  const STATION_ADMIN_ROLES = new Set(['super_admin', 'station_admin']);
  const VOTER_ROLES = new Set(['super_admin', 'voter_officer']);
  const RESULT_ROLES = new Set(['super_admin', 'station_admin', 'election_officer', 'auditor']);

  const ROLE_PAGES = {
    super_admin: new Set([
      'dashboard', 'stations', 'voters', 'device', 'results',
      'analytics', 'reports', 'logs', 'audit', 'staff',
    ]),
    station_admin: new Set(['dashboard', 'stations', 'device', 'results', 'logs']),
    voter_officer: new Set(['dashboard', 'voters', 'logs']),
    candidate_officer: new Set(['dashboard', 'stations', 'logs']),
    election_officer: new Set(['dashboard', 'results', 'analytics', 'reports', 'logs']),
    auditor: new Set(['dashboard', 'results', 'analytics', 'reports', 'audit']),
  };

  const ROLE_DESCRIPTIONS = {
    super_admin: 'Full access to stations, voters, hardware, results, analytics, audit trail, and staff accounts.',
    station_admin: 'Create stations, manage station lock/reuse, connect or pair devices, load stations, and open/close polling.',
    voter_officer: 'Connect voting hardware and enrol/manage voters for polling stations.',
    candidate_officer: 'Configure ballot candidate choices (2 or 3 candidates) for editable stations.',
    election_officer: 'Collect and verify polling results and inspect election analytics and reports.',
    auditor: 'Read-only inspection of verified station results, analytics, reports, and the audit trail.',
  };

  const DASHBOARD_FLOWS = {
    super_admin: [
      ['stations', 'Stations & Ballot Setup', 'Create polling stations, set candidates, and configure reuse delays.'],
      ['voters', 'Voter Enrolment', 'Enrol voters step by step using the fingerprint sensor.'],
      ['device', 'Device Provisioning & Polling', 'Connect hardware, load the station roster, and start standalone polling.'],
      ['results', 'Collect & Verify Results', 'Close polling on the device and verify the official tally.'],
      ['analytics', 'Analytics & Reports', 'Inspect turnout metrics and export printable reports.'],
      ['audit', 'Audit Trail & Staff', 'Verify system integrity and manage staff permissions.'],
    ],
    station_admin: [
      ['stations', 'Station Setup & Lock Controls', 'Create stations and manage reuse waiting periods.'],
      ['device', 'Connect, Pair & Load Device', 'Prepare the voting unit and start standalone polling.'],
      ['results', 'Close Polling & Collect Result', 'Retrieve the signed tally after polling closes.'],
    ],
    voter_officer: [
      ['voters', 'Enrol Voters', 'Connect a voting unit and guide voters through biometric enrolment.'],
      ['logs', 'Review Device Activity', 'Monitor live capture events and saved enrolment logs.'],
    ],
    candidate_officer: [
      ['stations', 'Configure Ballot Candidates', 'Set and preview 2 or 3 candidate choices for the active station.'],
    ],
    election_officer: [
      ['results', 'Close & Collect Results', 'Connect the polling device and verify official station tallies.'],
      ['analytics', 'View Election Analytics', 'Monitor verified turnout and candidate totals across stations.'],
      ['reports', 'Export Official Reports', 'Download CSV summaries or print official reports.'],
    ],
    auditor: [
      ['results', 'Inspect Station Results', 'Review read-only verified tallies for each polling station.'],
      ['analytics', 'Review Turnout Analytics', 'Inspect verified turnout and candidate vote distribution.'],
      ['audit', 'Verify Audit Trail', 'Run an integrity check across all recorded system events.'],
    ],
  };

  const ENROLL_EVENT_MAP = {
    'EVT starting_enrolment': { phase: 1, text: 'Preparing fingerprint sensor…' },
    'EVT place_finger_1': { phase: 1, text: "Place the voter's finger on the sensor (scan 1 of 2)." },
    'EVT remove_finger': { phase: 2, text: 'Lift the finger off the sensor.' },
    'EVT place_finger_2': { phase: 3, text: 'Place the same finger again (scan 2 of 2).' },
    'EVT verify_place_finger': { phase: 4, text: 'Place the finger once more to confirm quality.' },
    'EVT checking_duplicates': { phase: 4, text: 'Checking against registered voters…' },
    'EVT voter_saved': { phase: 5, text: 'Fingerprint verified and voter saved.' },
  };

  const state = {
    serverUrl: '',
    token: '',
    setupTokenRequired: false,
    user: null,
    sid: null,
    stationDetail: null,
    voters: [],
    analytics: null,
    deviceStatus: { connected: false, authenticated: false, port: null, device: null },
    ws: null,
    busy: false,
    stationTab: 'overview',
    deviceTab: 'workflow',
    pairCountdown: { timer: null, remaining: 0, code: null },
  };

  class ApiUiError extends Error {
    constructor(message, { reason = '', solutions = [] } = {}) {
      super(message);
      this.name = 'ApiUiError';
      this.reason = reason || message;
      this.solutions = Array.isArray(solutions) ? solutions : [];
    }
  }

  // ---------- Storage & Server URL ----------
  function readStorage(store, key) {
    try {
      return store.getItem(key) ?? '';
    } catch {
      return '';
    }
  }

  function writeStorage(store, key, value) {
    try {
      if (value) store.setItem(key, value);
      else store.removeItem(key);
    } catch {
      // Storage may be disabled in restricted contexts.
    }
  }

  function isLocalOriginAllowed(parsed) {
    const sameOriginAllowed =
      ALLOWED_PROTOCOLS.has(location.protocol) && parsed.origin === location.origin;
    return LOCAL_HOSTS.has(parsed.hostname) || sameOriginAllowed;
  }

  function validateLocalServerUrl(raw) {
    const clean = String(raw ?? '').trim().replace(/\/+$/, '');
    let parsed;
    try {
      parsed = new URL(clean);
    } catch {
      throw new ApiUiError('Invalid local server URL.', {
        reason: `"${clean}" is not a valid URL.`,
        solutions: ['Enter a valid local URL such as http://127.0.0.1:8000 or http://localhost:8000.'],
      });
    }
    if (!ALLOWED_PROTOCOLS.has(parsed.protocol)) {
      throw new ApiUiError('Unsupported protocol.', {
        reason: `Server URL must use http:// or https:// (got ${parsed.protocol}).`,
        solutions: ['Use http://127.0.0.1:8000 for your local Bio-Vote server.'],
      });
    }
    if (!isLocalOriginAllowed(parsed)) {
      throw new ApiUiError('Remote servers are blocked.', {
        reason: `Host "${parsed.hostname}" is not a local machine address. All operations must stay local-only.`,
        solutions: [
          'Use http://127.0.0.1:8000 or http://localhost:8000 pointing to the server on your local machine.',
        ],
      });
    }
    return parsed.origin;
  }

  function resolveInitialServerUrl() {
    const saved = readStorage(localStorage, 'bioVoteServerUrl');
    if (saved) {
      try {
        return validateLocalServerUrl(saved);
      } catch {
        // Ignore invalid persisted URL and fall back to default.
      }
    }
    if (ALLOWED_PROTOCOLS.has(location.protocol) && LOCAL_HOSTS.has(location.hostname)) {
      return location.origin;
    }
    return 'http://127.0.0.1:8000';
  }

  const apiUrl = (path) => `${state.serverUrl}/api${path}`;
  const wsUrl = (path) => `${state.serverUrl.replace(/^http/i, 'ws')}/api${path}`;

  function renderServerStatus(online, labelOverride) {
    const pill = $('serverStatusPill');
    const lbl = $('serverUrlLabel');
    if (pill) {
      pill.textContent = labelOverride ?? (online ? 'Server: Connected' : 'Server: Offline');
      pill.className = online ? 'pill on' : 'pill off';
    }
    if (lbl) lbl.textContent = state.serverUrl;
  }

  // ---------- DOM & UI Helpers ----------
  function errorMessage(errOrText) {
    return errOrText?.message ? errOrText.message : String(errOrText ?? '');
  }

  function el(tag, text, cls) {
    const node = document.createElement(tag);
    if (text != null) node.textContent = String(text);
    if (cls) node.className = cls;
    return node;
  }

  function buildErrorNode(errOrText) {
    if (errOrText instanceof ApiUiError && (errOrText.solutions.length || errOrText.reason)) {
      const box = el('div', null, 'err-box');
      box.append(el('strong', errOrText.reason || errOrText.message));
      if (errOrText.solutions.length) {
        const ul = el('ul', null, 'err-solutions');
        for (const solution of errOrText.solutions) ul.append(el('li', solution));
        box.append(ul);
      }
      return box;
    }
    return document.createTextNode(errorMessage(errOrText));
  }

  function banner(textOrErr, good = false) {
    const node = $('banner');
    if (good) {
      node.textContent = errorMessage(textOrErr);
      node.className = 'banner good';
    } else {
      node.replaceChildren(buildErrorNode(textOrErr));
      node.className = 'banner';
    }
    node.hidden = false;
  }

  const clearBanner = () => {
    $('banner').hidden = true;
  };

  function setMsg(id, textOrErr, cls = '') {
    const node = $(id);
    if (!node) return;
    if (cls === 'err' && textOrErr instanceof ApiUiError && textOrErr.solutions.length) {
      node.replaceChildren(buildErrorNode(textOrErr));
    } else {
      node.textContent = errorMessage(textOrErr);
    }
    node.className = cls ? `msg ${cls}` : 'msg';
  }

  function makeCheckRow(label, ok, badgeText) {
    const variant = ok === true ? 'ok' : ok === false ? 'bad' : 'warn';
    const row = el('div', null, 'check-row');
    row.append(el('span', label), el('span', badgeText, `check-badge ${variant}`));
    return row;
  }

  function renderEmptyRow(body, colSpan, message) {
    const tr = document.createElement('tr');
    const td = el('td', message, 'muted');
    td.colSpan = colSpan;
    tr.append(td);
    body.replaceChildren(tr);
  }

  function renderKpiCards(container, items) {
    container.replaceChildren(
      ...items.map(([label, value, note]) => {
        const card = el('article', null, 'kpi');
        card.append(
          el('div', label, 'kpi-label'),
          el('div', value, 'kpi-value'),
          el('div', note, 'kpi-note'),
        );
        return card;
      }),
    );
  }

  function renderStationTableRows(body, stations) {
    body.replaceChildren(
      ...stations.map((s) => {
        const tr = document.createElement('tr');
        tr.append(
          el('td', `${s.station_id} · ${s.name}`),
          el('td', s.registered),
          el('td', s.has_verified_result ? s.voted : 'Pending'),
          el('td', s.has_verified_result ? s.not_voted : 'Pending'),
          el('td', s.has_verified_result ? `${s.turnout_percent}%` : '—'),
          el('td', s.status_label),
        );
        return tr;
      }),
    );
  }

  function appendLiveLog(line) {
    const box = $('log');
    if (!box) return;
    box.textContent += `${line}\n`;
    if (box.textContent.length > 60_000) {
      box.textContent = box.textContent.slice(-40_000);
    }
    box.scrollTop = box.scrollHeight;
  }

  function isRoleAllowed(node, role) {
    const allow = node.dataset.roleAllow;
    return !allow || (Boolean(role) && allow.split(',').includes(role));
  }

  function applyStep(stepAttr, indAttr, step) {
    for (const panel of document.querySelectorAll(`[data-${stepAttr}]`)) {
      panel.hidden = Number(panel.dataset[toCamel(stepAttr)]) !== step;
    }
    for (const ind of document.querySelectorAll(`[data-${indAttr}]`)) {
      const n = Number(ind.dataset[toCamel(indAttr)]);
      ind.classList.toggle('active', n === step);
      ind.classList.toggle('done', n < step);
      if (n === step) ind.setAttribute('aria-current', 'step');
      else ind.removeAttribute('aria-current');
    }
  }

  function toCamel(kebab) {
    return kebab.replace(/-([a-z])/g, (_, ch) => ch.toUpperCase());
  }

  function applyTabs(tabAttr, panelAttr, activeTab, panelRoleCheck = null) {
    const tabKey = toCamel(tabAttr);
    const panelKey = toCamel(panelAttr);
    for (const btn of document.querySelectorAll(`[data-${tabAttr}]`)) {
      const active = btn.dataset[tabKey] === activeTab;
      btn.classList.toggle('active', active);
      btn.setAttribute('aria-selected', String(active));
      btn.tabIndex = active ? 0 : -1;
    }
    for (const panel of document.querySelectorAll(`[data-${panelAttr}]`)) {
      const allowed = panelRoleCheck ? panelRoleCheck(panel) : true;
      panel.hidden = !allowed || panel.dataset[panelKey] !== activeTab;
    }
  }

  function wireTablistKeys(tabAttr, onSelect) {
    const key = toCamel(tabAttr);
    const tabs = [...document.querySelectorAll(`[data-${tabAttr}]`)];
    for (const tab of tabs) {
      tab.addEventListener('keydown', (ev) => {
        const visible = tabs.filter((t) => !t.hidden);
        const idx = visible.indexOf(tab);
        if (idx === -1) return;
        let nextIdx = -1;
        if (ev.key === 'ArrowRight') nextIdx = (idx + 1) % visible.length;
        else if (ev.key === 'ArrowLeft') nextIdx = (idx - 1 + visible.length) % visible.length;
        else if (ev.key === 'Home') nextIdx = 0;
        else if (ev.key === 'End') nextIdx = visible.length - 1;
        if (nextIdx === -1) return;
        ev.preventDefault();
        const target = visible[nextIdx];
        target.focus();
        onSelect(target.dataset[key]);
      });
    }
  }

  const getCandidateNames = () =>
    ['cand1', 'cand2', 'cand3'].map((id) => $(id).value.trim()).filter(Boolean);

  // ---------- Accessible Modal Dialog ----------
  function openDialog({ title, desc = '', fields = [], confirmLabel = 'Confirm', danger = false }) {
    return new Promise((resolve) => {
      const dlg = $('appDialog');
      const form = $('dialogForm');
      const box = $('dialogFields');
      const err = $('dialogErr');
      const btnOk = $('dialogConfirm');
      const btnCancel = $('dialogCancel');
      const ac = new AbortController();

      $('dialogTitle').textContent = title;
      $('dialogDesc').textContent = desc;
      err.textContent = '';
      btnOk.textContent = confirmLabel;
      btnOk.className = danger ? 'danger' : 'primary';

      const inputs = new Map();
      box.replaceChildren(
        ...fields.map((f) => {
          const lbl = el('label', f.label);
          const inp = document.createElement('input');
          inp.type = f.type ?? 'text';
          inp.value = f.value ?? '';
          if (f.placeholder) inp.placeholder = f.placeholder;
          if (f.maxLength) inp.maxLength = f.maxLength;
          if (f.autocomplete) inp.autocomplete = f.autocomplete;
          lbl.append(inp);
          inputs.set(f.name, inp);
          return lbl;
        }),
      );

      const finish = (value) => {
        ac.abort();
        dlg.close();
        resolve(value);
      };

      form.addEventListener(
        'submit',
        (ev) => {
          ev.preventDefault();
          const out = {};
          for (const f of fields) {
            const val = inputs.get(f.name).value;
            if (f.required && !val.trim()) {
              err.textContent = `${f.label} is required.`;
              return;
            }
            out[f.name] = val;
          }
          finish(out);
        },
        { signal: ac.signal },
      );

      btnCancel.addEventListener('click', () => finish(null), { signal: ac.signal });
      dlg.addEventListener('cancel', () => finish(null), { signal: ac.signal });
      dlg.showModal();
      inputs.values().next().value?.focus();
    });
  }

  // ---------- API Client ----------
  function makeOfflineError(networkErr) {
    const hint = networkErr?.message ? ` (${networkErr.message})` : '';
    return new ApiUiError(`Cannot reach local server at ${state.serverUrl}${hint}`, {
      reason: `Cannot connect to the local Bio-Vote server at ${state.serverUrl}.`,
      solutions: [
        'Start the server on your local machine.',
        'Verify the Local Server URL matches the host and port where the server is listening (default http://127.0.0.1:8000).',
        'If using the online UI, allow local network access in your browser if prompted, then click Retry.',
      ],
    });
  }

  function makeResponseError(res, data) {
    const reason = data?.reason
      ? String(data.reason)
      : data?.detail
        ? String(data.detail)
        : `${res.status} ${res.statusText || 'Request failed'}`;
    const solutions = Array.isArray(data?.solutions) ? data.solutions.map(String) : [];
    const message = data?.detail ? String(data.detail) : reason;
    return new ApiUiError(message, { reason, solutions });
  }

  async function fetchJson(path, options, fallback = {}) {
    let res;
    try {
      res = await fetch(apiUrl(path), options);
    } catch (err) {
      renderServerStatus(false);
      throw makeOfflineError(err);
    }
    const data = await res.json().catch(() => fallback);
    return { res, data };
  }

  async function api(path, method = 'GET', body) {
    const opts = {
      method,
      headers: { 'X-Session-Token': state.token },
    };
    if (body != null) {
      opts.headers['Content-Type'] = 'application/json';
      opts.body = JSON.stringify(body);
    }
    const { res, data } = await fetchJson(path, opts);
    renderServerStatus(true);
    if (!res.ok) {
      if (res.status === 401 && $('appShell') && !$('appShell').hidden) {
        resetToAuth('Your session has expired. Please sign in again.');
      }
      throw makeResponseError(res, data);
    }
    return data;
  }

  async function authRequest(path, body = {}, extraHeaders = {}) {
    const { res, data } = await fetchJson(path, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...extraHeaders },
      body: JSON.stringify(body),
    });
    renderServerStatus(true);
    if (!res.ok) throw makeResponseError(res, data);
    return data;
  }

  // ---------- Device Serial & WebSocket ----------
  function renderDeviceStatus(status) {
    state.deviceStatus = status ?? { connected: false, authenticated: false };
    const conn = $('conn');
    const link = $('e2eeBadge');
    const btn = $('btnConnect');

    if (status?.connected) {
      const d = status.device ?? {};
      const flags = [];
      if (d.corrupt) flags.push('STORAGE ISSUE');
      if (d.sensor_ok === false) flags.push('SENSOR ISSUE');
      const suffix = flags.length ? ` · ${flags.join(', ')}` : '';
      conn.textContent = `Hardware: ${d.device_id || status.port} (${d.state || 'CONNECTED'}${suffix})`;
      conn.className = d.corrupt || d.sensor_ok === false ? 'pill off' : 'pill on';
      btn.textContent = 'Disconnect';
      link.textContent = status.authenticated ? 'Link: Verified' : 'Link: Unpaired';
      link.className = status.authenticated ? 'pill on' : 'pill off';
    } else {
      conn.textContent = 'Hardware: Offline';
      conn.className = 'pill off';
      link.textContent = 'Link: Offline';
      link.className = 'pill off';
      btn.textContent = 'Connect';
    }
    refreshFlowChecklists();
    renderDashboard();
  }

  async function refreshSerialPorts() {
    const { ports } = await api('/device/ports');
    const sel = $('serialPortSel');
    const prev = sel.value;
    if (!ports.length) {
      sel.replaceChildren(new Option('No ports found', ''));
      return;
    }
    sel.replaceChildren(...ports.map((p) => new Option(`${p.port_name} · ${p.description}`, p.port_name)));
    if (prev && ports.some((p) => p.port_name === prev)) sel.value = prev;
  }

  async function refreshDeviceStatus() {
    renderDeviceStatus(await api('/device/status'));
  }

  async function connectOrDisconnectDevice() {
    if (state.deviceStatus.connected) {
      renderDeviceStatus(await api('/device/disconnect', 'POST', {}));
      banner('Voting unit disconnected.', true);
      return;
    }
    const port = $('serialPortSel').value;
    if (!port) throw new Error('Select a device port first.');
    renderDeviceStatus(await api('/device/connect', 'POST', { port_name: port }));
    banner(`Connected to voting unit on ${port}.`, true);
  }

  function renderPairingBanner() {
    const b = $('banner');
    if (!b) return;
    const { remaining, code } = state.pairCountdown;
    const msg = code
      ? `Confirm code ${code} on device and press Button 1`
      : 'Press Button 1 on the device to confirm pairing';
    b.className = 'banner good';
    b.replaceChildren(
      el('span', remaining > 0 ? msg : `${msg} — waiting for response…`),
      el('span', `${Math.max(0, remaining)}s`, 'countdown-pill'),
    );
    b.hidden = false;
  }

  function startPairingCountdown(seconds = 30) {
    stopPairingCountdown(false);
    state.pairCountdown.remaining = seconds;
    renderPairingBanner();
    state.pairCountdown.timer = setInterval(() => {
      state.pairCountdown.remaining = Math.max(0, state.pairCountdown.remaining - 1);
      renderPairingBanner();
      if (state.pairCountdown.remaining <= 0) {
        clearInterval(state.pairCountdown.timer);
        state.pairCountdown.timer = null;
      }
    }, 1_000);
  }

  function stopPairingCountdown(clearCode = true) {
    if (state.pairCountdown.timer) {
      clearInterval(state.pairCountdown.timer);
      state.pairCountdown.timer = null;
    }
    if (clearCode) {
      state.pairCountdown.code = null;
      state.pairCountdown.remaining = 0;
    }
  }

  async function pairNewDevice() {
    const port = $('serialPortSel').value;
    if (!port) throw new Error('Select the port of the new unpaired voting unit first.');
    const form = await openDialog({
      title: 'Pair New Voting Unit',
      desc: 'Enter an optional ID, then confirm the 6-digit code on the device using Button 1.',
      confirmLabel: 'Start Pairing',
      fields: [
        {
          name: 'deviceId',
          label: 'Device ID (optional, 1–15 chars)',
          placeholder: 'Leave blank to auto-assign',
          maxLength: 15,
        },
      ],
    });
    if (!form) return;
    state.pairCountdown.code = null;
    startPairingCountdown(30);
    try {
      const st = await api('/device/pair', 'POST', {
        port_name: port,
        device_id: form.deviceId.trim() || null,
      });
      stopPairingCountdown();
      renderDeviceStatus(st);
      banner('Device paired and ready for use.', true);
      await loadPairedDevices();
    } finally {
      stopPairingCountdown();
    }
  }

  function updateScanProgress(activePhase) {
    for (const dot of document.querySelectorAll('.scan-dot')) {
      const p = Number(dot.dataset.scanPhase);
      dot.classList.toggle('done', p < activePhase);
      dot.classList.toggle('active', p === activePhase);
    }
  }

  function handleWsEvent(msg) {
    appendLiveLog(`[${msg.topic}] ${msg.event}`);
    if (msg.topic === 'enroll') {
      const base = String(msg.event ?? '').trim().split(/\s+/).slice(0, 2).join(' ');
      const info = ENROLL_EVENT_MAP[base];
      if (info) {
        updateScanProgress(info.phase);
        setMsg('enrollMsg', info.text, 'big');
      } else {
        setMsg('enrollMsg', msg.event, 'big');
      }
      return;
    }
    if (msg.topic === 'load') {
      setMsg('loadMsg', String(msg.event).replace(/^EVT\s+/, ''), 'big');
      return;
    }
    if (msg.topic === 'pairing') {
      const evt = String(msg.event ?? '');
      const code = evt.match(/code=(?<code>[0-9A-F]{6})/)?.groups?.code;
      if (code) {
        state.pairCountdown.code = code;
        if (state.pairCountdown.timer) renderPairingBanner();
        else startPairingCountdown(30);
      } else if (evt.includes('confirm_pairing_button')) {
        startPairingCountdown(30);
      }
    }
  }

  function openWebSocket() {
    closeWebSocket();
    if (!state.token) return;
    const ws = new WebSocket(wsUrl(`/device/ws?token=${enc(state.token)}`));
    ws.addEventListener('message', (ev) => {
      try {
        const msg = JSON.parse(ev.data);
        if (msg.type === 'status') renderDeviceStatus(msg);
        else if (msg.type === 'log') appendLiveLog(`[${msg.level}] ${msg.message}`);
        else if (msg.type === 'event') handleWsEvent(msg);
      } catch {
        // Ignore malformed WebSocket payloads.
      }
    });
    state.ws = ws;
  }

  function closeWebSocket() {
    if (!state.ws) return;
    try {
      state.ws.close();
    } catch {
      // Ignore close errors.
    }
    state.ws = null;
  }

  // ---------- Stations & Ballot Flow ----------
  async function loadStations(keep) {
    const list = await api('/stations');
    const sel = $('stationSel');
    if (!list.length) {
      sel.replaceChildren(new Option('No stations yet', ''));
      state.sid = null;
      state.stationDetail = null;
      $('stationInfo').textContent = 'Create a station to begin.';
      $('votersBody').replaceChildren();
      $('enrollCount').textContent = '0 enrolled';
      renderStationOverview();
      refreshFlowChecklists();
      renderDashboard();
      return;
    }
    sel.replaceChildren(...list.map((s) => new Option(`${s.station_id} · ${s.name}`, s.station_id)));
    const want = keep && list.some((s) => s.station_id === keep) ? keep : list[0].station_id;
    sel.value = want;
    await selectStation(want);
  }

  async function selectStation(sid) {
    state.sid = sid;
    if (!sid) return;
    const d = await api(`/stations/${enc(sid)}`);
    state.stationDetail = d;
    $('cand1').value = d.candidates[0] ?? '';
    $('cand2').value = d.candidates[1] ?? '';
    $('cand3').value = d.candidates[2] ?? '';
    $('stationInfo').textContent =
      `Status: ${d.status} · Cycle ${d.cycle_no} · Voters: ${d.voters} / ${d.max_voters} · Candidates: ${d.candidates.length}`;

    renderStationOverview();
    renderStationReuse(d);
    const role = state.user?.role;
    if (VOTER_ROLES.has(role)) await refreshVoters();
    if (RESULT_ROLES.has(role)) await loadLatestStationResult();
    refreshFlowChecklists();
    renderDashboard();
  }

  function renderStationOverview() {
    const box = $('stationOverviewContent');
    if (!box) return;
    const d = state.stationDetail;
    if (!d) {
      box.replaceChildren(el('p', 'No polling station selected. Use "+ New Station" to create one.', 'muted'));
      return;
    }
    const items = [
      ['Station', `${d.station_id} · ${d.name}`],
      ['Status', d.status],
      ['Active Cycle', `Cycle ${d.cycle_no}`],
      ['Enrolled Voters', `${d.voters} / ${d.max_voters}`],
      ['Ballot Choices', d.candidates.length ? d.candidates.join(', ') : 'Not configured'],
      ['Editing Access', d.is_locked ? 'Locked' : 'Unlocked'],
    ];
    box.replaceChildren(
      ...items.map(([k, v]) => {
        const tile = el('div', null, 'summary-tile');
        tile.append(el('span', k), el('strong', v));
        return tile;
      }),
    );
  }

  function setStationTab(tab) {
    state.stationTab = tab;
    applyTabs('station-tab', 'station-panel', tab, (panel) => isRoleAllowed(panel, state.user?.role));
    if (tab === 'candidates') setCandStep(1);
  }

  function openStationCreateFlow(open) {
    $('stationCreateFlow').hidden = !open;
    $('stationModeTabs').hidden = open;
    if (open) {
      for (const panel of document.querySelectorAll('[data-station-panel]')) panel.hidden = true;
      applyStep('sc-step', 'sc-step-ind', 1);
      $('newSid').focus();
    } else {
      setStationTab(state.stationTab);
    }
  }

  function setCandStep(step) {
    applyStep('cand-step', 'cand-step-ind', step);
    if (step !== 2) return;
    $('candPreviewBox').replaceChildren(
      ...getCandidateNames().map((name, idx) => {
        const item = el('div', null, 'preview-item');
        item.append(el('strong', `Button ${idx + 1}`), el('span', name));
        return item;
      }),
    );
  }

  function renderStationReuse(d) {
    const toggle = $('stationUnlockToggle');
    const delay = $('reuseDelayMinutes');
    const save = $('btnSaveReuseDelay');
    delay.value = d.reuse_delay_minutes || 60;
    delay.disabled = !d.can_edit_delay;
    save.disabled = !d.can_edit_delay;
    $('reuseDelayHelp').textContent = d.can_edit_delay
      ? 'Editable before loading onto a device.'
      : 'Locked once loaded.';

    if (d.status === 'result_received') {
      toggle.checked = false;
      toggle.disabled = !d.unlock_ready;
      $('reuseStateTitle').textContent = d.unlock_ready
        ? 'Station locked — ready for next cycle'
        : 'Station locked after verified results';
      $('reuseStateText').textContent = d.unlock_ready
        ? `Switch ON to archive cycle ${d.cycle_no} and open cycle ${d.cycle_no + 1}.`
        : `Locked until ${d.unlock_at ? new Date(d.unlock_at).toLocaleString() : 'pending'}.`;
    } else if (d.manual_locked) {
      toggle.checked = false;
      toggle.disabled = false;
      $('reuseStateTitle').textContent = 'Station manually locked';
      $('reuseStateText').textContent = `Switch ON to re-enable editing for cycle ${d.cycle_no}.`;
    } else {
      toggle.checked = true;
      toggle.disabled = false;
      $('reuseStateTitle').textContent = 'Station unlocked';
      $('reuseStateText').textContent = `Editing enabled for cycle ${d.cycle_no}.`;
    }
    updateButtons();

    if (STATION_ADMIN_ROLES.has(state.user?.role)) {
      api(`/stations/${enc(state.sid)}/history`)
        .then((cycles) => {
          const h = $('reuseHistory');
          if (cycles.length > 1) {
            h.replaceChildren(
              el('strong', 'Previous cycles'),
              ...cycles.slice(1).map((c) => el('p', `Cycle ${c.cycle_no} · ${c.registered_count} voters · ${c.status}`, 'muted')),
            );
          } else {
            h.textContent = 'No previous station cycles.';
          }
        })
        .catch(() => {});
    }
  }

  // ---------- Voters Flow ----------
  function openEnrollFlow(open) {
    $('enrollFlowCard').hidden = !open;
    if (!open) return;
    setEnrollStep(1);
    updateScanProgress(0);
    setMsg('enrollMsg', 'Click Start Fingerprint Scan when the voter is ready.', 'big');
    $('btnEnrollAnother').hidden = true;
    $('btnEnroll').hidden = false;
  }

  function setEnrollStep(step) {
    applyStep('enroll-step', 'enroll-step-ind', step);
    if (step === 1) refreshFlowChecklists();
    if (step === 3) {
      $('enrollConfirmSummary').textContent =
        `Station: ${state.sid} · Voter: ${$('vName').value.trim()} (${$('vId').value.trim()})`;
    }
  }

  function renderVotersTable() {
    const q = $('voterSearch').value.trim().toLowerCase();
    const filtered = q
      ? state.voters.filter(
          (v) =>
            v.name.toLowerCase().includes(q) ||
            v.voter_id.toLowerCase().includes(q) ||
            v.ref.toLowerCase().includes(q),
        )
      : state.voters;
    const body = $('votersBody');
    if (!filtered.length) {
      renderEmptyRow(body, 6, state.voters.length ? 'No matching voters.' : 'No voters enrolled yet.');
    } else {
      body.replaceChildren(
        ...filtered.map((v) => {
          const tr = document.createElement('tr');
          const td = document.createElement('td');
          const del = el('button', 'Remove');
          del.disabled = Boolean(state.stationDetail?.is_locked);
          del.addEventListener(
            'click',
            guard(del, async () => {
              const ok = await openDialog({
                title: 'Remove Voter',
                desc: `Remove ${v.name} (${v.ref}) from station ${state.sid}?`,
                confirmLabel: 'Remove Voter',
                danger: true,
              });
              if (!ok) return;
              await api(`/stations/${enc(state.sid)}/voters/${enc(v.ref)}`, 'DELETE');
              await loadStations(state.sid);
            }),
          );
          td.append(del);
          tr.append(
            el('td', v.ref),
            el('td', v.name),
            el('td', v.voter_id),
            el('td', v.dob || '—'),
            el('td', v.gender || '—'),
            td,
          );
          return tr;
        }),
      );
    }
    $('enrollCount').textContent = `${state.voters.length} enrolled`;
  }

  async function refreshVoters() {
    if (!state.sid) return;
    state.voters = await api(`/stations/${enc(state.sid)}/voters`);
    renderVotersTable();
  }

  async function enrollVoter() {
    if (!state.sid) throw new Error('Select a station first.');
    if (!state.deviceStatus.authenticated) throw new Error('Connect a verified device first.');
    const name = $('vName').value.trim();
    const voterId = $('vId').value.trim();
    if (!name || !voterId) throw new Error('Enter voter name and voter ID.');

    updateScanProgress(1);
    setMsg('enrollMsg', 'Waiting for finger on the fingerprint sensor…', 'big');
    const saved = await api(`/stations/${enc(state.sid)}/enroll`, 'POST', {
      name,
      voter_id: voterId,
      dob: $('vDob').value || null,
      gender: $('vGender').value || null,
    });
    updateScanProgress(5);
    for (const id of ['vName', 'vId', 'vDob', 'vGender']) $(id).value = '';
    $('btnEnroll').hidden = true;
    $('btnEnrollAnother').hidden = false;
    await loadStations(state.sid);
    setMsg('enrollMsg', `Registered as ${saved.ref} (match quality score: ${saved.score}).`, 'good');
  }

  // ---------- Device Provisioning Flow ----------
  function setDeviceTab(tab) {
    state.deviceTab = tab;
    applyTabs('device-tab', 'device-panel', tab);
    if (tab === 'registry') loadPairedDevices().catch((err) => banner(err));
  }

  function setDeviceStep(step) {
    applyStep('dev-step', 'dev-step-ind', step);
    refreshFlowChecklists();
  }

  async function loadStationToDevice() {
    if (!state.sid) throw new Error('Select a station first.');
    setMsg('loadMsg', 'Transferring voter roster and ballot to device…', 'big');
    const res = await api(`/stations/${enc(state.sid)}/device-load`, 'POST', {});
    setMsg('loadMsg', `Station ${res.station_id} loaded (${res.voters} voters).`, 'good');
    await loadStations(state.sid);
    await refreshDeviceStatus();
  }

  async function loadPairedDevices() {
    if (!STATION_ADMIN_ROLES.has(state.user?.role)) return;
    const rows = await api('/device/devices');
    const body = $('pairedDevicesBody');
    if (!rows.length) {
      renderEmptyRow(body, 6, 'No paired devices yet.');
      return;
    }
    body.replaceChildren(
      ...rows.map((d) => {
        const tr = document.createElement('tr');
        const td = document.createElement('td');
        if (state.user.role === 'super_admin' && !d.revoked) {
          const btn = el('button', 'Revoke');
          btn.addEventListener(
            'click',
            guard(btn, async () => {
              const ok = await openDialog({
                title: 'Revoke Paired Device',
                desc: `Revoke trust for device ${d.device_id}? It will no longer be able to connect.`,
                confirmLabel: 'Revoke Device',
                danger: true,
              });
              if (!ok) return;
              await api(`/device/devices/${enc(d.device_id)}`, 'DELETE');
              await loadPairedDevices();
            }),
          );
          td.append(btn);
        }
        tr.append(
          el('td', d.device_id),
          el('td', new Date(d.paired_at).toLocaleString()),
          el('td', d.paired_by),
          el('td', d.last_port || '—'),
          el('td', d.revoked ? 'Revoked' : 'Trusted'),
          td,
        );
        return tr;
      }),
    );
  }

  // ---------- Results Flow ----------
  const setResultStep = (step) => applyStep('res-step', 'res-step-ind', step);

  async function loadLatestStationResult() {
    const audBox = $('auditorResultBox');
    const resBox = $('resultBox');
    if (!state.sid) return;
    try {
      const latest = await api(`/stations/${enc(state.sid)}/result`);
      if (audBox) renderResult(audBox, latest);
      if (state.user && state.user.role !== 'auditor' && resBox) {
        renderResult(resBox, latest);
        setResultStep(3);
      }
    } catch {
      audBox?.replaceChildren(el('span', 'No result collected for this station cycle yet.', 'muted'));
      if (state.user && state.user.role !== 'auditor') {
        if (resBox) {
          resBox.replaceChildren();
          resBox.hidden = true;
        }
        setResultStep(1);
      }
    }
  }

  async function collectResult() {
    if (!state.sid) throw new Error('Select a station first.');
    const v = await api(`/stations/${enc(state.sid)}/device-collect-result`, 'POST', {});
    renderResult($('resultBox'), v);
    setResultStep(3);
    await loadStations(state.sid);
    await refreshDeviceStatus();
  }

  function renderResult(box, v) {
    const nodes = [
      el(
        'div',
        v.verified ? 'Verified Official Tally' : 'Verification Failed — Result Rejected',
        `verdict ${v.verified ? 'ok' : 'bad'}`,
      ),
    ];
    if (v.issues?.length) {
      const ul = document.createElement('ul');
      for (const issue of v.issues) ul.append(el('li', issue));
      nodes.push(ul);
    }
    const tbl = el('table', null, 'tbl');
    const thead = document.createElement('thead');
    const hr = document.createElement('tr');
    for (const h of ['Button', 'Candidate', 'Votes']) hr.append(el('th', h));
    thead.append(hr);
    const tb = document.createElement('tbody');
    for (const t of v.tallies ?? []) {
      const tr = document.createElement('tr');
      tr.append(el('td', t.position), el('td', t.name), el('td', t.votes));
      tb.append(tr);
    }
    tbl.append(thead, tb);
    nodes.push(
      tbl,
      el('p', `Voted: ${v.voted} / ${v.voters_total} · Collected: ${new Date(v.received_at).toLocaleString()}`, 'muted'),
    );
    box.replaceChildren(...nodes);
    box.hidden = false;
  }

  // ---------- Flow Checklists & Dashboard ----------
  function refreshFlowChecklists() {
    const st = state.stationDetail;
    const dev = state.deviceStatus;
    const connected = Boolean(dev?.connected && dev.authenticated);
    const devInfo = dev?.device ?? {};

    const enrollList = $('enrollChecklist');
    if (enrollList) {
      enrollList.replaceChildren(
        makeCheckRow('Active polling station selected', Boolean(st), st ? `${st.station_id} (${st.name})` : 'None'),
        makeCheckRow('Station unlocked for enrolment', Boolean(st && !st.is_locked), st?.is_locked ? 'Locked' : 'Ready'),
        makeCheckRow('Voting hardware connected & verified', connected, connected ? devInfo.device_id : 'Connect in top bar'),
        makeCheckRow(
          'Fingerprint sensor status',
          connected ? (devInfo.sensor_ok !== false ? true : null) : false,
          !connected ? 'Offline' : devInfo.sensor_ok === false ? 'Not detected (will retry on scan)' : 'Ready',
        ),
      );
      $('btnEnrollStep1Next').disabled = !(st && !st.is_locked && connected);
    }

    const devStep1 = $('devStep1Summary');
    if (devStep1) {
      devStep1.replaceChildren(
        makeCheckRow('Voting unit connected', Boolean(dev?.connected), dev?.connected ? dev.port : 'Not connected'),
        makeCheckRow('Unit paired & verified', connected, connected ? `${devInfo.device_id} (${devInfo.state})` : 'Pending'),
      );
    }

    const devLoad = $('devLoadChecklist');
    if (devLoad) {
      const hasCands = Boolean(st?.candidates?.length >= 2);
      const hasVoters = Boolean(st?.voters > 0);
      devLoad.replaceChildren(
        makeCheckRow('Active station selected', Boolean(st), st ? st.station_id : 'None'),
        makeCheckRow('Ballot candidates configured (2–3)', hasCands, hasCands ? `${st.candidates.length} set` : 'Missing'),
        makeCheckRow('Voters enrolled', hasVoters, st ? `${st.voters} enrolled` : '0'),
        makeCheckRow('Device ready for loading', connected, connected ? devInfo.state : 'Offline'),
      );
      $('btnLoad').disabled = !(st && !st.is_locked && hasCands && hasVoters && connected);
    }

    const resList = $('resultChecklist');
    if (resList) {
      const readyForResult = Boolean(st && connected && (devInfo.state === 'VOTING' || devInfo.state === 'CLOSED'));
      resList.replaceChildren(
        makeCheckRow('Active station selected', Boolean(st), st ? `${st.station_id} (Cycle ${st.cycle_no})` : 'None'),
        makeCheckRow('Device connected', connected, connected ? `${devInfo.device_id} (${devInfo.state})` : 'Offline'),
        makeCheckRow('Polling ready to close/collect', readyForResult, readyForResult ? 'Ready' : devInfo.state || 'Not ready'),
      );
    }
  }

  function renderDashboard() {
    const user = state.user;
    if (!user) return;
    const st = state.stationDetail;
    const dev = state.deviceStatus;
    const statusRow = $('dashboardStatusRow');
    const flowList = $('dashboardFlowList');
    if (!statusRow || !flowList) return;

    const tiles = [
      ['Signed-In Role', user.role_label, user.username],
      ['Active Station', st ? st.station_id : 'None', st ? `${st.name} (${st.status})` : 'No stations created'],
    ];
    if (HARDWARE_ROLES.has(user.role)) {
      tiles.push([
        'Hardware Status',
        dev?.connected ? (dev.device?.state ?? 'Connected') : 'Offline',
        dev?.connected ? (dev.device?.device_id ?? dev.port) : 'Select a port above',
      ]);
    }
    if (st) {
      tiles.push(['Station Progress', `${st.voters} / ${st.max_voters}`, `${st.candidates.length} candidates · Cycle ${st.cycle_no}`]);
    }
    renderKpiCards(statusRow, tiles);

    const steps = DASHBOARD_FLOWS[user.role] ?? [];
    flowList.replaceChildren(
      ...steps.map(([page, title, desc], idx) => {
        const li = document.createElement('li');
        const a = el('a', null, 'flow-card');
        a.href = `#/${page}`;
        const main = el('div', null, 'flow-card-main');
        const txt = document.createElement('div');
        txt.append(el('strong', title), el('span', desc));
        main.append(el('div', String(idx + 1), 'flow-num'), txt);
        a.append(main, el('span', '›', 'muted'));
        li.append(a);
        return li;
      }),
    );
  }

  // ---------- Analytics & Reports ----------
  async function refreshAnalytics() {
    const data = await api('/analytics');
    state.analytics = data;
    const filter = $('analyticsStationFilter');
    const prev = filter.value || 'all';
    filter.replaceChildren(
      new Option('All stations', 'all'),
      ...data.stations.map((s) => new Option(`${s.station_id} · ${s.name}`, s.station_id)),
    );
    filter.value = data.stations.some((s) => s.station_id === prev) ? prev : 'all';
    renderAnalytics(data);
    renderReport(data);
  }

  function renderBars(target, items, nameKey, valueKey) {
    if (!items.length) {
      target.replaceChildren(el('p', 'No data yet.', 'muted'));
      return;
    }
    const max = Math.max(1, ...items.map((i) => i[valueKey] || 0));
    target.replaceChildren(
      ...items.map((item) => {
        const row = el('div', null, 'bar-row');
        const trk = el('div', null, 'bar-track');
        const fill = el('div', null, 'bar-fill');
        fill.style.width = `${((item[valueKey] || 0) / max) * 100}%`;
        trk.append(fill);
        row.append(el('div', item[nameKey]), trk, el('div', item[valueKey], 'bar-value'));
        return row;
      }),
    );
  }

  function renderAnalytics(data) {
    const filter = $('analyticsStationFilter').value;
    const stations = filter === 'all' ? data.stations : data.stations.filter((s) => s.station_id === filter);
    const completed = stations.filter((s) => s.has_verified_result);
    const reg = stations.reduce((sum, s) => sum + s.registered, 0);
    const repReg = completed.reduce((sum, s) => sum + s.registered, 0);
    const voted = completed.reduce((sum, s) => sum + s.voted, 0);
    const notVoted = completed.reduce((sum, s) => sum + s.not_voted, 0);
    const turnout = repReg ? `${((voted / repReg) * 100).toFixed(1)}%` : '—';

    renderKpiCards($('analyticsKpis'), [
      ['Registered Voters', reg, 'Selected station(s)'],
      ['Voted (Verified)', voted, 'Verified results only'],
      ['Not Voted (Verified)', notVoted, 'Completed stations'],
      ['Turnout', turnout, `${completed.length} / ${stations.length} completed`],
    ]);

    const pie = $('turnoutPie');
    if (!repReg) {
      pie.replaceChildren(el('p', 'No verified results yet.', 'muted'));
    } else {
      const pct = (voted / repReg) * 100;
      const wrap = el('div', null, 'donut-chart');
      wrap.style.background = `conic-gradient(var(--ok) 0 ${pct}%, var(--bad) ${pct}% 100%)`;
      const hole = el('div', null, 'donut-hole');
      hole.append(el('div', `${pct.toFixed(1)}%`, 'donut-percent'), el('div', 'turnout', 'donut-caption'));
      wrap.append(hole);
      pie.replaceChildren(wrap);
    }

    renderBars(
      $('registeredByStation'),
      stations.map((s) => ({ name: s.station_id, value: s.registered })),
      'name',
      'value',
    );

    $('stationVotingProgress').replaceChildren(
      ...completed.map((s) => {
        const denom = Math.max(1, s.registered);
        const r = el('div', null, 'stack-row');
        const h = el('div', null, 'stack-heading');
        h.append(el('span', s.station_id), el('span', `${s.voted}/${s.registered}`));
        const trk = el('div', null, 'stack-track');
        const vDiv = el('div', null, 'stack-voted');
        vDiv.style.width = `${(s.voted / denom) * 100}%`;
        const nvDiv = el('div', null, 'stack-not-voted');
        nvDiv.style.width = `${(s.not_voted / denom) * 100}%`;
        trk.append(vDiv, nvDiv);
        r.append(h, trk);
        return r;
      }),
    );

    const candTotals = new Map();
    const selSet = new Set(stations.map((s) => s.station_id));
    for (const entry of data.candidate_by_station ?? []) {
      if (!selSet.has(entry.station_id)) continue;
      for (const item of entry.items) {
        candTotals.set(item.name, (candTotals.get(item.name) ?? 0) + item.votes);
      }
    }
    renderBars(
      $('candidateVoteChart'),
      Array.from(candTotals.entries(), ([name, votes]) => ({ name, votes })),
      'name',
      'votes',
    );

    renderStationTableRows($('analyticsStationsBody'), stations);
    $('analyticsUpdated').textContent = `Updated: ${new Date(data.generated_at).toLocaleString()}`;
  }

  function renderReport(data) {
    $('reportGeneratedAt').textContent = `Generated: ${new Date(data.generated_at).toLocaleString()}`;
    $('reportSummary').replaceChildren(
      ...[
        ['Registered', data.totals.registered_all_stations],
        ['Voted (Verified)', data.totals.voted_verified],
        ['Not Voted', data.totals.not_voted_verified],
        ['Pending Voters', data.totals.pending_result_voters],
      ].map(([label, value]) => {
        const d = el('div', null, 'report-metric');
        d.append(el('strong', value), el('span', label));
        return d;
      }),
    );
    renderStationTableRows($('reportStationsBody'), data.stations);
    $('reportCandidatesBody').replaceChildren(
      ...(data.candidate_totals ?? []).map((c) => {
        const tr = document.createElement('tr');
        tr.append(el('td', c.name), el('td', c.votes));
        return tr;
      }),
    );
  }

  function exportCsv() {
    if (!state.analytics) throw new Error('Refresh report data first.');
    const esc = (v) => {
      let t = v == null ? '' : String(v);
      if (/^[=+\-@]/.test(t)) t = `'${t}`;
      return `"${t.replaceAll('"', '""')}"`;
    };
    const lines = [
      ['Station ID', 'Name', 'Registered', 'Voted', 'Not Voted', 'Turnout %', 'Status'].map(esc).join(','),
      ...state.analytics.stations.map((s) =>
        [s.station_id, s.name, s.registered, s.voted, s.not_voted, s.turnout_percent, s.status_label]
          .map(esc)
          .join(','),
      ),
    ];
    const blob = new Blob([`\ufeff${lines.join('\r\n')}`], { type: 'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'bio-vote-report.csv';
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 0);
  }

  // ---------- Audit, Logs, Staff ----------
  async function loadAudit() {
    const rows = await api('/audit?limit=200');
    $('auditBody').replaceChildren(
      ...rows.map((r) => {
        const tr = document.createElement('tr');
        tr.append(
          el('td', new Date(r.at).toLocaleString()),
          el('td', r.actor),
          el('td', r.event),
          el('td', r.detail),
          el('td', `${(r.entry_hash ?? '').slice(0, 14)}…`),
        );
        return tr;
      }),
    );
    setMsg('auditMsg', `Showing ${rows.length} audit entries.`);
  }

  async function verifyAuditChain() {
    const res = await api('/audit/verify');
    if (res.valid) {
      setMsg('auditMsg', `Integrity verified across all ${res.entries_checked} audit entries.`, 'good');
      banner(`Audit trail verified (${res.entries_checked} entries).`, true);
    } else {
      setMsg('auditMsg', `Tampering detected at entry #${res.broken_id}: ${res.reason}`, 'err');
      banner(`Audit integrity check failed: ${res.reason}`);
    }
  }

  function setLogTab(tab) {
    applyTabs('log-tab', 'log-panel', tab);
    if (tab === 'history') loadDeviceLogs().catch((err) => banner(err));
  }

  async function loadDeviceLogs() {
    const query = state.sid ? `&station_id=${enc(state.sid)}` : '';
    const rows = await api(`/device-logs?limit=200${query}`);
    $('deviceLogsBody').replaceChildren(
      ...rows.map((r) => {
        const tr = document.createElement('tr');
        tr.append(
          el('td', new Date(r.at).toLocaleString()),
          el('td', r.station_id || '—'),
          el('td', r.actor),
          el('td', r.level),
          el('td', r.message),
        );
        return tr;
      }),
    );
    $('deviceLogsMsg').textContent = `${rows.length} recorded entries`;
  }

  function openStaffFlow(open) {
    $('staffCreateFlow').hidden = !open;
    if (!open) return;
    applyStep('staff-step', 'staff-step-ind', 1);
    updateRoleScopePreview();
    $('newStaffUsername').focus();
  }

  function updateRoleScopePreview() {
    const role = $('newStaffRole').value;
    $('roleScopePreview').replaceChildren(
      makeCheckRow('Assigned Authority', true, role),
      el('p', ROLE_DESCRIPTIONS[role] ?? '', 'muted'),
    );
  }

  async function loadStaffUsers() {
    const users = await api('/users');
    $('staffUsersBody').replaceChildren(
      ...users.map((u) => {
        const tr = document.createElement('tr');
        const td = document.createElement('td');
        const toggle = el('button', u.active ? 'Disable' : 'Enable');
        if (u.username === state.user.username && u.role === 'super_admin') toggle.disabled = true;
        toggle.addEventListener(
          'click',
          guard(toggle, async () => {
            await api(`/users/${enc(u.username)}/active`, 'PATCH', { active: !u.active });
            await loadStaffUsers();
          }),
        );
        const reset = el('button', 'Reset Password');
        if (u.username === state.user.username) reset.disabled = true;
        reset.addEventListener(
          'click',
          guard(reset, async () => {
            const form = await openDialog({
              title: `Reset Password for ${u.username}`,
              desc: 'All active sessions for this user will be signed out.',
              confirmLabel: 'Update Password',
              fields: [
                {
                  name: 'password',
                  label: 'New Password (12+ chars)',
                  type: 'password',
                  required: true,
                  autocomplete: 'new-password',
                },
              ],
            });
            if (!form) return;
            await api(`/users/${enc(u.username)}/password`, 'PUT', { password: form.password });
            banner(`Password updated for ${u.username}.`, true);
          }),
        );
        const actions = el('div', null, 'table-actions');
        actions.append(toggle, reset);
        td.append(actions);
        tr.append(el('td', u.username), el('td', u.role_label), el('td', u.active ? 'Active' : 'Disabled'), td);
        return tr;
      }),
    );
  }

  // ---------- Auth, Navigation, Guard ----------
  function saveSession(token) {
    state.token = token ?? '';
    writeStorage(sessionStorage, 'evmSessionToken', state.token);
  }

  function resetToAuth(message) {
    stopPairingCountdown();
    saveSession('');
    state.user = null;
    state.sid = null;
    state.stationDetail = null;
    state.voters = [];
    state.analytics = null;
    closeWebSocket();
    for (const id of ['votersBody', 'pairedDevicesBody', 'auditBody', 'deviceLogsBody', 'staffUsersBody']) {
      $(id)?.replaceChildren();
    }
    if ($('log')) $('log').textContent = '';
    $('appShell').hidden = true;
    $('authGate').hidden = false;
    $('setupPanel').hidden = true;
    $('loginPanel').hidden = false;
    if (message) setMsg('authMsg', message, 'err');
  }

  function updateButtons() {
    $('btnStart').disabled = !$('chkStart').checked;
    const locked = Boolean(state.stationDetail?.is_locked);
    for (const id of ['cand1', 'cand2', 'cand3', 'btnSaveCands', 'btnEnroll', 'btnLoad']) {
      const node = $(id);
      if (node) node.disabled = locked;
    }
  }

  function guard(btn, fn) {
    return async () => {
      if (state.busy) return;
      state.busy = true;
      btn.disabled = true;
      clearBanner();
      try {
        await fn();
      } catch (err) {
        banner(err);
      } finally {
        state.busy = false;
        btn.disabled = false;
        updateButtons();
        refreshFlowChecklists();
      }
    };
  }

  const roleCanSeePage = (role, page) => Boolean(ROLE_PAGES[role]?.has(page));

  function applyRoleUI() {
    const role = state.user?.role;
    if (!role) return;
    for (const node of document.querySelectorAll('[data-role-allow]')) {
      node.hidden = !isRoleAllowed(node, role);
    }
    for (const link of document.querySelectorAll('[data-page-link]')) {
      link.hidden = !roleCanSeePage(role, link.dataset.pageLink);
    }
    $('whoami').textContent = `${state.user.username} · ${state.user.role_label}`;
    $('whoami').className = 'pill on';
    setStationTab(role === 'candidate_officer' ? 'candidates' : 'overview');
  }

  function renderPageFromHash() {
    const req = location.hash.match(/^#\/?(?<page>[^?]*)/)?.groups?.page || 'dashboard';
    const role = state.user?.role;
    const page = role && roleCanSeePage(role, req) ? req : 'dashboard';
    if (location.hash !== `#/${page}`) history.replaceState(null, '', `#/${page}`);

    for (const view of document.querySelectorAll('[data-page-view]')) {
      view.hidden = view.dataset.pageView !== page || !isRoleAllowed(view, role);
    }
    for (const link of document.querySelectorAll('.main-nav a')) {
      if (link.dataset.pageLink === page) link.setAttribute('aria-current', 'page');
      else link.removeAttribute('aria-current');
    }

    $('contextBar').hidden = !state.user || !STATION_CONTEXT_PAGES.has(page);

    if (!state.token || !state.user) return;
    if (page === 'dashboard') renderDashboard();
    else if (page === 'stations') openStationCreateFlow(false);
    else if (page === 'analytics' || page === 'reports') refreshAnalytics().catch((err) => banner(err));
    else if (page === 'staff' && roleCanSeePage(role, 'staff')) loadStaffUsers().catch((err) => banner(err));
    else if (page === 'audit' && roleCanSeePage(role, 'audit')) loadAudit().catch((err) => banner(err));
    else if (page === 'logs' && roleCanSeePage(role, 'logs')) loadDeviceLogs().catch((err) => banner(err));
    else if (page === 'device' && roleCanSeePage(role, 'device')) {
      refreshFlowChecklists();
      if (state.deviceTab === 'registry') loadPairedDevices().catch((err) => banner(err));
    } else if (page === 'results') {
      refreshFlowChecklists();
    }
  }

  async function completeSignIn(token) {
    saveSession(token);
    state.user = await api('/auth/me');
    $('authGate').hidden = true;
    $('appShell').hidden = false;
    applyRoleUI();
    renderPageFromHash();
    openWebSocket();
    await loadStations();
    if (HARDWARE_ROLES.has(state.user.role)) {
      await refreshSerialPorts().catch(() => {});
      await refreshDeviceStatus().catch(() => {});
    }
    renderDashboard();
  }

  async function fetchServerAuthStatus() {
    const { res, data } = await fetchJson('/auth/status', undefined, null);
    if (!res.ok || typeof data?.setup_required !== 'boolean') {
      renderServerStatus(false);
      throw new ApiUiError(`Unexpected response from ${state.serverUrl}`, {
        reason: `The endpoint at ${state.serverUrl} did not return Bio-Vote server status (HTTP ${res.status}).`,
        solutions: [
          'Confirm your local Bio-Vote server is running on this URL and port.',
          'Click Server URL to point to http://127.0.0.1:8000 (or your custom local port).',
        ],
      });
    }
    renderServerStatus(true);
    return data;
  }

  async function checkLocalServerAndAuth() {
    renderServerStatus(false, 'Server: Checking…');
    setMsg('authMsg', '');
    try {
      const status = await fetchServerAuthStatus();
      const saved = readStorage(sessionStorage, 'evmSessionToken');
      if (saved) {
        saveSession(saved);
        try {
          await completeSignIn(saved);
          return;
        } catch {
          saveSession('');
        }
      }
      $('authGate').hidden = false;
      $('appShell').hidden = true;
      $('setupPanel').hidden = !status.setup_required;
      $('loginPanel').hidden = status.setup_required;
      const requireToken =
        status.setup_required && status.setup_token_required !== false;
      state.setupTokenRequired = requireToken;
      $('setupTokenField').hidden = !requireToken;
      $('setupToken').required = requireToken;
      if (!requireToken) $('setupToken').value = '';
    } catch (err) {
      $('authGate').hidden = false;
      $('appShell').hidden = true;
      $('setupPanel').hidden = true;
      $('loginPanel').hidden = false;
      setMsg('authMsg', err, 'err');
    }
  }

  async function configureLocalServer() {
    const form = await openDialog({
      title: 'Local Server Connection',
      desc: 'All hardware, biometric, and database operations run strictly on your local server.',
      confirmLabel: 'Save & Connect',
      fields: [
        {
          name: 'url',
          label: 'Local Server URL',
          value: state.serverUrl,
          placeholder: 'http://127.0.0.1:8000',
          required: true,
        },
      ],
    });
    if (!form) return;
    const validated = validateLocalServerUrl(form.url);
    state.serverUrl = validated;
    writeStorage(localStorage, 'bioVoteServerUrl', validated);
    renderServerStatus(false, 'Server: Checking…');
    if ($('appShell') && !$('appShell').hidden) {
      closeWebSocket();
      try {
        await fetchServerAuthStatus();
        openWebSocket();
        await loadStations();
        banner(`Connected to local server ${state.serverUrl}.`, true);
      } catch (err) {
        banner(err);
      }
    } else {
      await checkLocalServerAndAuth();
    }
  }

  // ---------- Event Wiring & Startup ----------
  function bindEvents() {
    window.addEventListener('hashchange', renderPageFromHash);

    $('btnRetryServer').addEventListener('click', guard($('btnRetryServer'), checkLocalServerAndAuth));
    $('btnConfigServerAuth').addEventListener('click', guard($('btnConfigServerAuth'), configureLocalServer));
    $('btnConfigServerApp').addEventListener('click', guard($('btnConfigServerApp'), configureLocalServer));

    $('btnRefreshPorts').addEventListener('click', guard($('btnRefreshPorts'), refreshSerialPorts));
    $('btnConnect').addEventListener('click', guard($('btnConnect'), connectOrDisconnectDevice));
    $('btnPair').addEventListener('click', guard($('btnPair'), pairNewDevice));

    // Station tabs & wizard
    for (const btn of document.querySelectorAll('[data-station-tab]')) {
      btn.addEventListener('click', () => setStationTab(btn.dataset.stationTab));
    }
    wireTablistKeys('station-tab', setStationTab);
    $('btnStartNewStationFlow').addEventListener('click', () => openStationCreateFlow(true));
    $('btnCancelStationFlow').addEventListener('click', () => openStationCreateFlow(false));
    $('btnStationStep1Next').addEventListener('click', () => {
      clearBanner();
      if (!$('newSid').value.trim() || !$('newName').value.trim()) {
        banner('Enter both Station ID and Station Name.');
        return;
      }
      applyStep('sc-step', 'sc-step-ind', 2);
    });
    $('btnStationStep2Back').addEventListener('click', () => applyStep('sc-step', 'sc-step-ind', 1));
    $('btnCreateStation').addEventListener(
      'click',
      guard($('btnCreateStation'), async () => {
        const sid = $('newSid').value.trim();
        const name = $('newName').value.trim();
        const delay = Number($('newStationDelay').value);
        await api('/stations', 'POST', { station_id: sid, name });
        if (delay && delay !== 60) {
          await api(`/stations/${enc(sid)}/reuse-delay`, 'PUT', { minutes: delay });
        }
        $('newSid').value = '';
        $('newName').value = '';
        $('newStationDelay').value = '60';
        openStationCreateFlow(false);
        await loadStations(sid);
        banner(`Station ${sid} created.`, true);
      }),
    );

    // Candidates wizard
    $('btnCandStep1Next').addEventListener('click', () => {
      clearBanner();
      if (getCandidateNames().length < 2) {
        banner('Enter at least 2 candidate names.');
        return;
      }
      setCandStep(2);
    });
    $('btnCandStep2Back').addEventListener('click', () => setCandStep(1));
    $('btnSaveCands').addEventListener(
      'click',
      guard($('btnSaveCands'), async () => {
        await api(`/stations/${enc(state.sid)}/candidates`, 'PUT', { names: getCandidateNames() });
        await loadStations(state.sid);
        setCandStep(1);
        banner('Ballot candidates saved.', true);
      }),
    );

    $('btnSaveReuseDelay').addEventListener(
      'click',
      guard($('btnSaveReuseDelay'), async () => {
        await api(`/stations/${enc(state.sid)}/reuse-delay`, 'PUT', {
          minutes: Number($('reuseDelayMinutes').value),
        });
        await selectStation(state.sid);
        banner('Waiting period saved.', true);
      }),
    );
    $('stationUnlockToggle').addEventListener(
      'change',
      guard($('stationUnlockToggle'), async () => {
        const wantsUnlocked = $('stationUnlockToggle').checked;
        if (state.stationDetail?.status === 'result_received') {
          if (!wantsUnlocked) return;
          const ok = await openDialog({
            title: 'Start Next Election Cycle',
            desc: `Archive cycle ${state.stationDetail.cycle_no} and reopen ${state.sid} for a new cycle?`,
            confirmLabel: 'Archive & Reopen',
          });
          if (!ok) {
            $('stationUnlockToggle').checked = false;
            return;
          }
          try {
            await api(`/stations/${enc(state.sid)}/unlock`, 'POST', {});
            await loadStations(state.sid);
          } catch (err) {
            if (state.stationDetail) renderStationReuse(state.stationDetail);
            throw err;
          }
          return;
        }
        try {
          await api(`/stations/${enc(state.sid)}/lock`, 'POST', { locked: !wantsUnlocked });
          await selectStation(state.sid);
        } catch (err) {
          if (state.stationDetail) renderStationReuse(state.stationDetail);
          throw err;
        }
      }),
    );

    // Voter enrolment wizard
    $('btnStartEnrollFlow').addEventListener('click', () => openEnrollFlow(true));
    $('btnCancelEnrollFlow').addEventListener('click', () => openEnrollFlow(false));
    $('btnEnrollStep1Next').addEventListener('click', () => setEnrollStep(2));
    $('btnEnrollStep2Back').addEventListener('click', () => setEnrollStep(1));
    $('btnEnrollStep2Next').addEventListener('click', () => {
      clearBanner();
      if (!$('vName').value.trim() || !$('vId').value.trim()) {
        banner('Enter both Full Name and Voter ID.');
        return;
      }
      setEnrollStep(3);
      updateScanProgress(0);
      setMsg('enrollMsg', 'Click Start Fingerprint Scan when the voter is ready.', 'big');
      $('btnEnroll').hidden = false;
      $('btnEnrollAnother').hidden = true;
    });
    $('btnEnrollStep3Back').addEventListener('click', () => setEnrollStep(2));
    $('btnEnroll').addEventListener('click', guard($('btnEnroll'), enrollVoter));
    $('btnEnrollAnother').addEventListener('click', () => {
      setEnrollStep(2);
      $('vName').focus();
    });
    $('voterSearch').addEventListener('input', renderVotersTable);

    // Device tabs & wizard
    for (const btn of document.querySelectorAll('[data-device-tab]')) {
      btn.addEventListener('click', () => setDeviceTab(btn.dataset.deviceTab));
    }
    wireTablistKeys('device-tab', setDeviceTab);
    for (const btn of document.querySelectorAll('[data-dev-step-ind]')) {
      btn.addEventListener('click', () => setDeviceStep(Number(btn.dataset.devStepInd)));
    }
    for (const btn of document.querySelectorAll('[data-dev-nav]')) {
      btn.addEventListener('click', () => setDeviceStep(Number(btn.dataset.devNav)));
    }
    $('btnDevStep1Next').addEventListener('click', () => setDeviceStep(2));
    $('btnDevStep2Next').addEventListener('click', () => setDeviceStep(3));
    $('btnDevStep3Next').addEventListener('click', () => setDeviceStep(4));
    $('btnLoad').addEventListener('click', guard($('btnLoad'), loadStationToDevice));
    $('btnWipe').addEventListener(
      'click',
      guard($('btnWipe'), async () => {
        const ok = await openDialog({
          title: 'Wipe Attached Device',
          desc: 'Clear all loaded station data and tallies from the attached voting unit?',
          confirmLabel: 'Wipe Device',
          danger: true,
        });
        if (!ok) return;
        await api('/device/wipe', 'POST', {});
        await refreshDeviceStatus();
        banner('Device wiped.', true);
      }),
    );
    $('btnBench').addEventListener(
      'click',
      guard($('btnBench'), async () => {
        setMsg('benchMsg', 'Place a finger on the sensor…', 'big');
        const r = await api('/device/bench', 'POST', {});
        setMsg('benchMsg', r.result, 'good');
      }),
    );
    $('btnStart').addEventListener(
      'click',
      guard($('btnStart'), async () => {
        await api('/device/start', 'POST', {});
        $('chkStart').checked = false;
        await refreshDeviceStatus();
        banner('Voting opened. The device is ready for standalone polling.', true);
      }),
    );
    $('btnRefreshDevices').addEventListener('click', guard($('btnRefreshDevices'), loadPairedDevices));

    // Results wizard
    $('btnResStep1Next').addEventListener('click', () => setResultStep(2));
    $('btnResStep2Back').addEventListener('click', () => setResultStep(1));
    $('btnResReset').addEventListener('click', () => setResultStep(1));
    $('btnResult').addEventListener('click', guard($('btnResult'), collectResult));

    // Analytics, reports, logs, audit
    $('btnRefreshAnalytics').addEventListener('click', guard($('btnRefreshAnalytics'), refreshAnalytics));
    $('btnRefreshReport').addEventListener('click', guard($('btnRefreshReport'), refreshAnalytics));
    $('btnExportCsv').addEventListener('click', guard($('btnExportCsv'), exportCsv));
    $('btnPrintReport').addEventListener('click', () => window.print());
    $('btnRefreshAudit').addEventListener('click', guard($('btnRefreshAudit'), loadAudit));
    $('btnVerifyAudit').addEventListener('click', guard($('btnVerifyAudit'), verifyAuditChain));
    for (const btn of document.querySelectorAll('[data-log-tab]')) {
      btn.addEventListener('click', () => setLogTab(btn.dataset.logTab));
    }
    wireTablistKeys('log-tab', setLogTab);
    $('btnRefreshDeviceLogs').addEventListener('click', guard($('btnRefreshDeviceLogs'), loadDeviceLogs));
    $('btnClearLog').addEventListener('click', () => {
      $('log').textContent = '';
    });

    // Staff wizard
    $('btnStartStaffFlow').addEventListener('click', () => openStaffFlow(true));
    $('btnCancelStaffFlow').addEventListener('click', () => openStaffFlow(false));
    $('btnStaffStep1Next').addEventListener('click', () => {
      clearBanner();
      if (!$('newStaffUsername').value.trim() || !$('newStaffPassword').value) {
        banner('Enter a username and temporary password.');
        return;
      }
      applyStep('staff-step', 'staff-step-ind', 2);
      updateRoleScopePreview();
    });
    $('btnStaffStep2Back').addEventListener('click', () => applyStep('staff-step', 'staff-step-ind', 1));
    $('newStaffRole').addEventListener('change', updateRoleScopePreview);
    $('btnCreateStaff').addEventListener(
      'click',
      guard($('btnCreateStaff'), async () => {
        const res = await api('/users', 'POST', {
          username: $('newStaffUsername').value.trim(),
          password: $('newStaffPassword').value,
          role: $('newStaffRole').value,
        });
        $('newStaffUsername').value = '';
        $('newStaffPassword').value = '';
        openStaffFlow(false);
        banner(`Created staff account ${res.username}.`, true);
        await loadStaffUsers();
      }),
    );

    // Auth forms
    const runBootstrap = guard($('btnBootstrap'), async () => {
      try {
        const pw = $('setupPassword').value;
        if (pw !== $('setupPasswordConfirm').value) throw new Error('Passwords do not match.');
        const setupToken = $('setupToken').value.trim();
        const headers =
          state.setupTokenRequired && setupToken
            ? { 'X-Admin-Token': setupToken }
            : {};
        const res = await authRequest(
          '/auth/bootstrap',
          { username: $('setupUsername').value.trim(), password: pw },
          headers,
        );
        await completeSignIn(res.session_token);
      } catch (err) {
        setMsg('authMsg', err, 'err');
        throw err;
      }
    });
    $('setupForm').addEventListener('submit', (ev) => {
      ev.preventDefault();
      runBootstrap();
    });

    const runLogin = guard($('btnLogin'), async () => {
      try {
        const res = await authRequest('/auth/login', {
          username: $('loginUsername').value.trim(),
          password: $('loginPassword').value,
        });
        $('loginPassword').value = '';
        await completeSignIn(res.session_token);
      } catch (err) {
        setMsg('authMsg', err, 'err');
        throw err;
      }
    });
    $('loginForm').addEventListener('submit', (ev) => {
      ev.preventDefault();
      runLogin();
    });

    $('btnChangePassword').addEventListener(
      'click',
      guard($('btnChangePassword'), async () => {
        const form = await openDialog({
          title: 'Change Password',
          desc: 'Changing your password will revoke all other active sessions.',
          confirmLabel: 'Change Password',
          fields: [
            { name: 'current', label: 'Current Password', type: 'password', required: true, autocomplete: 'current-password' },
            { name: 'next', label: 'New Password (12+ chars)', type: 'password', required: true, autocomplete: 'new-password' },
          ],
        });
        if (!form) return;
        const res = await api('/auth/change-password', 'POST', {
          current_password: form.current,
          new_password: form.next,
        });
        saveSession(res.session_token);
        banner('Password updated.', true);
      }),
    );
    $('btnLogout').addEventListener(
      'click',
      guard($('btnLogout'), async () => {
        try {
          await api('/auth/logout', 'POST', {});
        } catch {
          // Proceed with local sign-out even if server logout fails.
        }
        resetToAuth('');
      }),
    );

    $('chkStart').addEventListener('change', updateButtons);
    $('stationSel').addEventListener('change', () => selectStation($('stationSel').value).catch((err) => banner(err)));
    $('analyticsStationFilter').addEventListener('change', () => {
      if (state.analytics) renderAnalytics(state.analytics);
    });
  }

  async function init() {
    state.serverUrl = resolveInitialServerUrl();
    renderServerStatus(false, 'Server: Checking…');
    if (!location.hash) history.replaceState(null, '', '#/dashboard');
    bindEvents();
    await checkLocalServerAndAuth();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init, { once: true });
  } else {
    init();
  }
})();
