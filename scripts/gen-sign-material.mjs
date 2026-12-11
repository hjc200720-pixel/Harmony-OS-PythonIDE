/**
 * gen-sign-material.mjs
 *
 * Generates the encrypted signing material that hvigor expects, so the RELEASE
 * .app can be built (and signed) by hvigor itself - no DevEco GUI needed.
 *
 * hvigor decrypts signingConfig passwords with DecipherUtil (see
 * hvigor-ohos-plugin/src/utils/decipher-util.js):
 *   materialDir   = dirname(storeFile)
 *   rootKey       = pbkdf2(xor(fd1, fd2, fd3, component) as utf8 string, salt, 10000, 16, sha256)
 *   workKey       = AES-128-GCM decrypt(rootKey, materialDir/material/ce/<file>)
 *   plainPassword = AES-128-GCM decrypt(workKey, hexPassword)
 * Cipher layout: uint32be(ctLen+16) | iv(12) | ciphertext | tag(16)
 *
 * Usage:
 *   node scripts/gen-sign-material.mjs <releaseDir> <projectDir>
 * where <releaseDir> holds password.txt, the .p12 and dl/*.cer, dl/*.p7b.
 */
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

const rel = process.argv[2];
const projectDir = process.argv[3];
if (!rel || !projectDir) { console.error('usage: node gen-sign-material.mjs <releaseDir> <projectDir>'); process.exit(1); }

const pwd = fs.readFileSync(path.join(rel, 'password.txt'), 'utf8').trim();
const p12 = path.join(rel, 'harmony-pyide.p12');
const materialDir = path.resolve(p12, '..');
const matRoot = path.join(materialDir, 'material');

// hvigor DecipherUtil.component (fixed constant)
const component = Buffer.from([49,243,9,115,214,175,91,184,211,190,177,88,101,131,192,119]);
function xor(a, b) { const o = Buffer.alloc(16); for (let i = 0; i < 16; i++) o[i] = a[i] ^ b[i]; return o; }
function encGcm(key, plaintext) {
  const iv = crypto.randomBytes(12);
  const c = crypto.createCipheriv('aes-128-gcm', key, iv);
  const ct = Buffer.concat([c.update(plaintext), c.final()]);
  const tag = c.getAuthTag();
  const hdr = Buffer.alloc(4); hdr.writeUInt32BE(ct.length + 16, 0);
  return Buffer.concat([hdr, iv, ct, tag]);
}
function decGcm(key, buf) {
  const e = buf.readUInt32BE(0);
  const i = buf.length - 4 - e;
  const iv = buf.slice(4, 4 + i);
  const tag = buf.slice(buf.length - 16);
  const ct = buf.slice(4 + i, buf.length - 16);
  const d = crypto.createDecipheriv('aes-128-gcm', key, iv);
  d.setAuthTag(tag);
  return Buffer.concat([d.update(ct), d.final()]);
}

fs.rmSync(matRoot, { recursive: true, force: true });
const fdComps = [];
for (let k = 1; k <= 3; k++) {
  const d = path.join(matRoot, 'fd', 'd' + k);
  fs.mkdirSync(d, { recursive: true });
  const b = crypto.randomBytes(16);
  fdComps.push(b);
  fs.writeFileSync(path.join(d, 'k'), b);
}
const salt = crypto.randomBytes(16);
fs.mkdirSync(path.join(matRoot, 'ac'), { recursive: true });
fs.writeFileSync(path.join(matRoot, 'ac', 's'), salt);
const combined = Buffer.from(xor(xor(xor(fdComps[0], fdComps[1]), fdComps[2]), component));
const rootKey = crypto.pbkdf2Sync(combined.toString(), salt, 10000, 16, 'sha256');
const workKey = crypto.randomBytes(16);
const ce = encGcm(rootKey, workKey);
fs.mkdirSync(path.join(matRoot, 'ce'), { recursive: true });
fs.writeFileSync(path.join(matRoot, 'ce', 'w'), ce);
const check = decGcm(crypto.pbkdf2Sync(combined.toString(), salt, 10000, 16, 'sha256'), ce);
if (!check.equals(workKey)) { console.error('material self-check failed'); process.exit(1); }
const hexPwd = encGcm(workKey, Buffer.from(pwd, 'utf8')).toString('hex');
if (decGcm(workKey, Buffer.from(hexPwd, 'hex')).toString('utf8') !== pwd) { console.error('password self-check failed'); process.exit(1); }

const signConfig = { signingConfigs: [ { name: 'release', type: 'HarmonyOS', material: {
  storeFile: p12,
  storePassword: hexPwd,
  keyAlias: 'harmonypyide',
  keyPassword: hexPwd,
  signAlg: 'SHA256withECDSA',
  profile: path.join(rel, 'dl', 'harmony-pythonide-releaseRelease.p7b'),
  certpath: path.join(rel, 'dl', 'harmony-pythonide-release.cer'),
} } ] };
fs.mkdirSync(path.join(projectDir, '.sign'), { recursive: true });
fs.writeFileSync(path.join(projectDir, '.sign', 'sign-config.json5'), JSON.stringify(signConfig, null, 2), 'utf8');
console.log('sign material generated: ' + matRoot);
console.log('sign-config written: ' + path.join(projectDir, '.sign', 'sign-config.json5'));
