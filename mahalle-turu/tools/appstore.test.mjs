import test from 'node:test';
import assert from 'node:assert/strict';
import { generateKeyPairSync, verify } from 'node:crypto';
import { jeton } from './appstore.mjs';
test('Apple jetonu ES256 ile doğrulanır', () => {
  const { privateKey, publicKey } = generateKeyPairSync('ec', { namedCurve: 'P-256' });
  const [a, b, c] = jeton(privateKey.export({ type: 'pkcs8', format: 'pem' }), 'KID', 'ISS', 1000).split('.');
  assert.deepEqual(JSON.parse(Buffer.from(a, 'base64url')), { alg: 'ES256', kid: 'KID', typ: 'JWT' });
  assert.deepEqual(JSON.parse(Buffer.from(b, 'base64url')), { iss: 'ISS', iat: 1000, exp: 1900, aud: 'appstoreconnect-v1' });
  assert.ok(verify('sha256', Buffer.from(`${a}.${b}`), { key: publicKey, dsaEncoding: 'ieee-p1363' }, Buffer.from(c, 'base64url')));
});
