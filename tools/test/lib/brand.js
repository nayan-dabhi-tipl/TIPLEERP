'use strict';
// brand.js - put a test picture into a brand slot (ptl_brand_asset: HEADER_LOGO, HEADER_LOGO_DARK, SIGNIN_BACKGROUND)
// or an application logo (ptl_app_logo) for a browser test, and restore the row EXACTLY afterwards (file columns,
// row_version, audit columns), so that the row-count rule (counts.sh compare) holds. The audit trigger is disabled only
// for the restore and enabled again, also after an error. A slot that already holds a client file is never touched:
// save() throws, the caller skips its test. Test pictures are generated here (no file of a client is read).
const zlib = require('zlib');
const db = require('./db');

function q(text) { return String(text).replace(/'/g, "''"); }

// ---------------------------------------------------------------- test pictures
function crc32(buf) {
  let c, crc = 0xffffffff;
  for (let n = 0; n < buf.length; n++) {
    c = (crc ^ buf[n]) & 0xff;
    for (let k = 0; k < 8; k++) { c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; }
    crc = (crc >>> 8) ^ c;
  }
  return (crc ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
}
// an RGB PNG of w x h whose pixel colour comes from fn(x, y) -> [r, g, b]
function png(w, h, fn) {
  const raw = Buffer.alloc((w * 3 + 1) * h);
  for (let y = 0; y < h; y++) {
    raw[y * (w * 3 + 1)] = 0;
    for (let x = 0; x < w; x++) {
      const [r, g, b] = fn(x, y);
      const o = y * (w * 3 + 1) + 1 + x * 3;
      raw[o] = r; raw[o + 1] = g; raw[o + 2] = b;
    }
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 2; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
  return Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}
// a wide test logo: a dark word mark block and a coloured mark (light mode) or the light variant (dark mode)
function testLogo(dark) {
  return png(160, 40, (x, y) => {
    const inMark = (x - 20) ** 2 + (y - 20) ** 2 < 15 ** 2;
    if (inMark) { return dark ? [120, 200, 255] : [0, 102, 204]; }
    if (x > 42 && x < 150 && y > 12 && y < 28 && (Math.floor(x / 6) % 3 !== 2)) { return dark ? [240, 240, 240] : [30, 30, 40]; }
    return dark ? [17, 24, 39] : [255, 255, 255];
  });
}
// a square application logo
function testAppLogo(dark) {
  return png(64, 64, (x, y) => {
    const d = Math.abs(x - 32) + Math.abs(y - 32);
    if (d < 22) { return dark ? [255, 196, 0] : [204, 51, 0]; }
    return dark ? [30, 30, 30] : [255, 255, 255];
  });
}
// a soft background picture (diagonal gradient with circles), 1200 x 800
function testBackground() {
  return png(1200, 800, (x, y) => {
    const t = (x + y) / 2000;
    const ring = Math.hypot(x - 900, y - 250) % 160 < 6 ? 30 : 0;
    return [Math.round(20 + 60 * t) + ring, Math.round(60 + 90 * t) + ring, Math.round(120 + 100 * (1 - t)) + ring];
  });
}

// ---------------------------------------------------------------- brand slots
async function saveSlot(code) {
  const p = await db.prefix();
  const row = await db.scalar(
    `select coalesce(dbms_lob.getlength(content), 0) || chr(1) || row_version || chr(1) || updated_by || chr(1) || ` +
    `to_char(updated_at, 'YYYY-MM-DD HH24:MI:SS.FF6') from ${p}_brand_asset where asset_code = '${q(code)}';`);
  if (row === null) { throw new Error('brand slot not found: ' + code); }
  const [len, rowVersion, updatedBy, updatedAt] = row.split('\u0001');
  if (Number(len) > 0) { throw new Error('brand slot ' + code + ' holds a client file: the test leaves it alone'); }
  return { code, rowVersion, updatedBy, updatedAt };
}

// writes the picture (trigger on: row_version moves, the url version changes as after a real upload)
async function setSlot(code, buffer, mime, fileName, width, height) {
  const p = await db.prefix();
  const b64 = buffer.toString('base64');
  const parts = b64.match(/.{1,3000}/g).map((s) => `   dbms_lob.append(l_c, to_clob('${s}'));`).join('\n');
  await db.run(`declare\n   l_c clob;\nbegin\n   dbms_lob.createtemporary(l_c, true);\n${parts}\n` +
    `   update ${p}_brand_asset set content = apex_web_service.clobbase642blob(l_c), mime_type = '${q(mime)}',\n` +
    `          file_name = '${q(fileName)}', image_width = ${Number(width) || 'null'}, image_height = ${Number(height) || 'null'}\n` +
    `    where asset_code = '${q(code)}';\n   commit;\nend;\n/`);
}

async function restoreSlot(saved) {
  const p = await db.prefix();
  await db.run(
    `begin\n` +
    `   execute immediate 'alter trigger ${p}_brand_asset_biu disable';\n` +
    `   update ${p}_brand_asset set content = null, mime_type = null, file_name = null, image_width = null,\n` +
    `          image_height = null, row_version = ${Number(saved.rowVersion)}, updated_by = '${q(saved.updatedBy)}',\n` +
    `          updated_at = to_timestamp('${saved.updatedAt}', 'YYYY-MM-DD HH24:MI:SS.FF6')\n` +
    `    where asset_code = '${q(saved.code)}';\n` +
    `   execute immediate 'alter trigger ${p}_brand_asset_biu enable';\n` +
    `   commit;\n` +
    `exception when others then\n` +
    `   begin execute immediate 'alter trigger ${p}_brand_asset_biu enable'; exception when others then null; end;\n` +
    `   raise;\n` +
    `end;\n/`);
}

// ---------------------------------------------------------------- application logos (rows are added, then deleted)
async function hasAppLogo(appCode) {
  const p = await db.prefix();
  return Number(await db.scalar(`select count(*) from ${p}_app_logo where app_code = '${q(appCode)}';`)) > 0;
}

async function setAppLogo(appCode, variant, buffer, mime, fileName, width, height) {
  const p = await db.prefix();
  const b64 = buffer.toString('base64');
  const parts = b64.match(/.{1,3000}/g).map((s) => `   dbms_lob.append(l_c, to_clob('${s}'));`).join('\n');
  await db.run(`declare\n   l_c clob;\nbegin\n   dbms_lob.createtemporary(l_c, true);\n${parts}\n` +
    `   insert into ${p}_app_logo (app_code, variant_code, file_name, mime_type, content, image_width, image_height)\n` +
    `   values ('${q(appCode)}', '${q(variant)}', '${q(fileName)}', '${q(mime)}', apex_web_service.clobbase642blob(l_c),\n` +
    `           ${Number(width) || 'null'}, ${Number(height) || 'null'});\n   commit;\nend;\n/`);
}

async function removeTestAppLogos(appCodes) {
  const p = await db.prefix();
  const list = appCodes.map((c) => `'${q(c)}'`).join(',');
  await db.run(`delete from ${p}_app_logo where app_code in (${list}) and file_name like 'zz-test-%';\ncommit;`);
}

module.exports = {
  png, testLogo, testAppLogo, testBackground,
  saveSlot, setSlot, restoreSlot, hasAppLogo, setAppLogo, removeTestAppLogos
};
