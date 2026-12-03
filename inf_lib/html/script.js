const $ = (id) => document.getElementById(id);
const post = (name, data = {}) =>
    fetch(`https://${GetParentResourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data),
    });

function el(tag, cls, text) {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text != null) e.textContent = text;
    return e;
}

let mode = null; // null | 'input' | 'alert' | 'context'

/* ---------- notifications ---------- */
function notify(d) {
    const n = el('div', 'notice ' + (d.type === 'success' ? 'success' : d.type === 'error' || d.type === 'warning' ? 'error' : 'inform'));
    if (d.title) n.append(el('div', 'title', d.title));
    if (d.description) n.append(el('div', 'desc', d.description));
    $('notices').append(n);
    setTimeout(() => {
        n.classList.add('out');
        setTimeout(() => n.remove(), 200);
    }, d.duration || 5000);
}

/* ---------- progress ---------- */
function showProgress(d) {
    $('p-label').textContent = d.label || '';
    $('p-hint').hidden = !d.canCancel;
    $('progress').hidden = false;
    const f = $('p-fill');
    f.style.transition = 'none';
    f.style.width = '0';
    void f.offsetWidth;
    f.style.transition = `width ${d.duration}ms linear`;
    f.style.width = '100%';
}

/* ---------- input dialog ---------- */
let inputRows = [], inputEls = [], inputAllowCancel = true;

function showInput(d) {
    mode = 'input';
    inputAllowCancel = d.allowCancel !== false;
    $('input-heading').textContent = d.heading || '';
    $('input-cancel').hidden = !inputAllowCancel;

    const box = $('input-fields');
    box.replaceChildren();
    inputRows = (d.rows || []).map((r) => (typeof r === 'string' ? { type: 'input', label: r } : r));
    inputEls = inputRows.map((r, i) => {
        const id = 'f' + i;
        const field = el('div', 'field' + (r.type === 'checkbox' ? ' check' : ''));
        const label = el('label', '', (r.label || '') + (r.required ? ' *' : ''));
        label.htmlFor = id;
        let input;

        if (r.type === 'select') {
            input = el('select');
            for (const o of r.options || []) {
                const opt = el('option', '', o.label ?? o.value);
                opt.value = o.value;
                input.append(opt);
            }
            if (r.default != null) input.value = r.default;
        } else if (r.type === 'textarea') {
            input = el('textarea');
            input.value = r.default ?? '';
            if (r.placeholder) input.placeholder = r.placeholder;
        } else if (r.type === 'checkbox') {
            input = el('input');
            input.type = 'checkbox';
            input.checked = !!(r.checked ?? r.default);
        } else {
            input = el('input');
            input.type = r.type === 'number' ? 'number' : r.password ? 'password' : 'text';
            if (r.type === 'number') {
                if (r.min != null) input.min = r.min;
                if (r.max != null) input.max = r.max;
                input.step = r.step ?? 1;
            } else if (r.max != null) input.maxLength = r.max;
            if (r.default != null) input.value = r.default;
            if (r.placeholder) input.placeholder = r.placeholder;
        }
        input.id = id;

        if (r.type === 'checkbox') field.append(input, label);
        else field.append(label);
        if (r.description) field.append(el('div', 'help', r.description));
        if (r.type !== 'checkbox') field.append(input);
        field.append(el('div', 'err'));
        box.append(field);
        return input;
    });

    $('overlay').hidden = false;
    $('alert-card').hidden = true;
    $('input-card').hidden = false;
    (inputEls[0] || $('input-confirm')).focus();
}

function submitInput() {
    const values = [];
    let firstBad = null;

    inputRows.forEach((r, i) => {
        const input = inputEls[i];
        const field = input.closest('.field');
        field.classList.remove('invalid');

        let v;
        if (r.type === 'checkbox') v = input.checked;
        else if (r.type === 'number') v = input.value === '' ? null : Number(input.value);
        else v = input.value === '' ? null : input.value;

        const missing = r.required && (r.type === 'checkbox' ? !v : v === null);
        const outOfRange = r.type === 'number' && v !== null && ((r.min != null && v < r.min) || (r.max != null && v > r.max));

        if (missing || outOfRange) {
            field.classList.add('invalid');
            field.querySelector('.err').textContent = missing
                ? 'This field is required'
                : `Enter a value between ${r.min ?? 'any'} and ${r.max ?? 'any'}`;
            firstBad = firstBad || input;
        }
        values.push(v);
    });

    if (firstBad) return firstBad.focus();
    closeUI();
    post('inputResult', { values });
}

function cancelInput() {
    if (!inputAllowCancel) return;
    closeUI();
    post('inputResult', { values: null });
}

/* ---------- alert dialog ---------- */
let alertCanCancel = false;

function showAlert(d) {
    mode = 'alert';
    alertCanCancel = !!d.cancel;
    $('alert-header').textContent = d.header || '';
    $('alert-content').textContent = d.content || '';
    $('alert-confirm').textContent = d.labels?.confirm || 'Confirm';
    $('alert-cancel').textContent = d.labels?.cancel || 'Cancel';
    $('alert-cancel').hidden = !alertCanCancel;

    $('overlay').hidden = false;
    $('input-card').hidden = true;
    $('alert-card').hidden = false;
    $('alert-confirm').focus();
}

function answerAlert(result) {
    closeUI();
    post('alertResult', { result });
}

/* ---------- context menu ---------- */
let ctxCanClose = true;

function metaLines(m) {
    if (!m) return [];
    if (typeof m === 'string') return [m];
    const entries = Array.isArray(m)
        ? m.map((x) => (typeof x === 'string' ? [null, x] : [x.label, x.value]))
        : Object.entries(m);
    return entries.map(([k, v]) => (k ? `${k}: ${v}` : String(v)));
}

function showContext(d) {
    mode = 'context';
    ctxCanClose = d.canClose !== false;
    $('ctx-title').textContent = d.title || '';
    $('ctx-back').hidden = !d.menu;
    $('ctx-close').hidden = !ctxCanClose;

    const list = $('ctx-list');
    list.replaceChildren();
    (d.options || []).forEach((o, i) => {
        const b = el('button', 'ctx-opt' + (o.readOnly ? ' readonly' : ''));
        b.type = 'button';
        b.disabled = !!o.disabled;

        const row = el('div', 'ctx-row');
        row.append(el('span', '', o.title || ''));
        if (o.arrow) row.append(el('span', '', '›'));
        b.append(row);

        if (o.description) b.append(el('div', 'ctx-desc', o.description));
        for (const line of metaLines(o.metadata)) b.append(el('div', 'ctx-meta', line));
        if (typeof o.progress === 'number') {
            const bar = el('div', 'ctx-bar');
            const fill = el('i');
            fill.style.width = Math.max(0, Math.min(100, o.progress)) + '%';
            bar.append(fill);
            b.append(bar);
        }

        b.addEventListener('click', () => {
            if (!o.disabled && !o.readOnly) post('contextSelect', { index: i + 1 });
        });
        list.append(b);
    });

    $('context').hidden = false;
    const first = list.querySelector('.ctx-opt:not(:disabled):not(.readonly)');
    if (first) first.focus();
}

/* ---------- text UI ---------- */
function showTextUI(d) {
    const box = $('textui');
    if (!d.show) { box.hidden = true; return; }
    box.textContent = d.text || '';
    box.className = ['left-center', 'top-center', 'bottom-center'].includes(d.position) ? d.position : 'right-center';
    box.hidden = false;
}

/* ---------- shared ---------- */
function closeUI() {
    $('overlay').hidden = true;
    $('input-card').hidden = true;
    $('alert-card').hidden = true;
    $('context').hidden = true;
    mode = null;
}

$('input-confirm').addEventListener('click', submitInput);
$('input-cancel').addEventListener('click', cancelInput);
$('alert-confirm').addEventListener('click', () => answerAlert('confirm'));
$('alert-cancel').addEventListener('click', () => answerAlert('cancel'));
$('ctx-back').addEventListener('click', () => post('contextBack'));
$('ctx-close').addEventListener('click', () => { closeUI(); post('contextClose'); });

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        if (mode === 'input') cancelInput();
        else if (mode === 'alert' && alertCanCancel) answerAlert('cancel');
        else if (mode === 'context' && ctxCanClose) { closeUI(); post('contextClose'); }
    } else if (e.key === 'Enter') {
        if (mode === 'input' && e.target.tagName !== 'TEXTAREA') { e.preventDefault(); submitInput(); }
    }
});

window.addEventListener('message', ({ data }) => {
    switch (data.type) {
        case 'notify': notify(data.data || {}); break;
        case 'progress': data.show ? showProgress(data) : ($('progress').hidden = true); break;
        case 'textui': showTextUI(data); break;
        case 'input': showInput(data); break;
        case 'alert': showAlert(data); break;
        case 'context': data.hide ? closeUI() : showContext(data); break;
    }
});
