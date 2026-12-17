'use strict';
// settings.js - the server address (Phase 8, D-179). Two sources, no address in code:
//   config/default.json            packed into the app: the profiles (DEV, PROD) and the default profile
//   <user data folder>/server.json the choice of this user: {"profile": "PROD"} or {"profile": "CUSTOM", "url": "..."}
const { app } = require('electron');
const fs = require('fs');
const path = require('path');
const defaults = require('../config/default.json');

const CUSTOM = 'CUSTOM';

function overrideFile() {
  return path.join(app.getPath('userData'), 'server.json');
}

// the address as it is used, or an error that says what to correct
function checkUrl(text) {
  let url;
  try {
    url = new URL(String(text || '').trim());
  } catch (e) {
    throw new Error('Enter the full address, starting with https://');
  }
  if (url.protocol !== 'https:') {
    throw new Error('Only https:// addresses are allowed.');
  }
  if (url.username || url.password) {
    throw new Error('The address must not hold a user name or password.');
  }
  return url.href;
}

function resolve(choice) {
  if (choice && choice.profile === CUSTOM) {
    return { profile: CUSTOM, url: checkUrl(choice.url) };
  }
  const profile = choice && Object.hasOwn(defaults.profiles, choice.profile) && defaults.profiles[choice.profile];
  if (!profile) {
    throw new Error('Choose a server.');
  }
  if (!profile.url) {
    throw new Error('The address of "' + profile.label + '" is not set in this version of the app. Enter it under '
      + 'Other address.');
  }
  return { profile: choice.profile, url: checkUrl(profile.url) };
}

function readOverride() {
  try {
    return resolve(JSON.parse(fs.readFileSync(overrideFile(), 'utf8')));
  } catch (e) {
    return null; // no file yet, or not usable: the default profile is used
  }
}

// {profile, url}; url is null when no usable address is configured
function current() {
  const override = readOverride();
  if (override) {
    return override;
  }
  try {
    return resolve({ profile: defaults.defaultProfile });
  } catch (e) {
    return { profile: defaults.defaultProfile, url: null };
  }
}

function save(choice) {
  const checked = resolve(choice);
  const stored = checked.profile === CUSTOM ? checked : { profile: checked.profile };
  fs.mkdirSync(path.dirname(overrideFile()), { recursive: true });
  fs.writeFileSync(overrideFile(), JSON.stringify(stored, null, 2) + '\n', 'utf8');
  return checked;
}

function profiles() {
  return Object.entries(defaults.profiles).map(([code, p]) => ({ code, label: p.label, url: p.url || '' }));
}

module.exports = { CUSTOM, current, save, profiles };
