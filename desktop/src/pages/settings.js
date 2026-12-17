'use strict';
// settings.js - the page Server settings; the checks are made by the app (src/settings.js)
const CUSTOM = 'CUSTOM';
const $ = (id) => document.getElementById(id);

const chosen = () => document.querySelector('input[name="profile"]:checked')?.value;

function showUrlField() {
  $('url-field').hidden = chosen() !== CUSTOM;
}

function addChoice(code, label, note, checked, disabled) {
  const row = document.createElement('label');
  row.className = 'choice';
  const radio = document.createElement('input');
  Object.assign(radio, { type: 'radio', name: 'profile', value: code, checked, disabled });
  radio.addEventListener('change', showUrlField);
  const text = document.createElement('span');
  text.textContent = label;
  const small = document.createElement('small');
  small.textContent = note;
  text.append(small);
  row.append(radio, text);
  $('choices').append(row);
}

async function save() {
  $('error').hidden = true;
  const result = await window.serverSettings.save({ profile: chosen(), url: $('url').value });
  if (result && result.error) {
    $('error').textContent = result.error;
    $('error').hidden = false;
  }
}

async function init() {
  const { current, profiles } = await window.serverSettings.get();
  $('current').textContent = current.url || 'not set';
  for (const p of profiles) {
    addChoice(p.code, p.label, p.url || 'The address is not set yet', p.code === current.profile, !p.url);
  }
  addChoice(CUSTOM, 'Other address', 'Enter the sign-in address of the portal', current.profile === CUSTOM, false);
  if (current.profile === CUSTOM) {
    $('url').value = current.url;
  }
  showUrlField();
  $('save').addEventListener('click', save);
  $('cancel').addEventListener('click', () => window.serverSettings.cancel());
  document.addEventListener('keydown', ({ key, target }) => {
    if (key === 'Escape') {
      window.serverSettings.cancel();
    } else if (key === 'Enter' && target === $('url')) {
      save();
    }
  });
}

init();
