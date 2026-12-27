// node --test modules/image-cdn/worker/worker.test.mjs
import assert from 'node:assert/strict';
import { afterEach, beforeEach, test } from 'node:test';
import worker from './worker.js';

const BUCKET_URL = 'https://objectstorage.example/p/secret/n/ns/b/media/o/';
const PICTURE = '/catalog/images/01kdg3v8m5x2y7z9q4r6s8t0ab/3/card.webp';
const realFetch = globalThis.fetch;
const realError = console.error;
let calls;
let logged;

const bucketAnswers = (response) => {
  globalThis.fetch = async (url, init) => {
    calls.push({ url: String(url), init });
    if (response instanceof Error) throw response;
    return response;
  };
};
const ask = (path, init) =>
  worker.fetch(new Request(`https://images.example.workers.dev${path}`, init), { BUCKET_URL });

beforeEach(() => {
  calls = [];
  logged = [];
  console.error = (...parts) => logged.push(parts.join(' '));
  bucketAnswers(
    new Response('webp', {
      headers: { 'Content-Type': 'text/html', 'Cache-Control': 'private', ETag: '"abc"', 'opc-request-id': 'x' }
    })
  );
});
afterEach(() => {
  globalThis.fetch = realFetch;
  console.error = realError;
});

test('a picture comes from the bucket and may be kept for a year', async () => {
  const res = await ask(PICTURE);
  assert.equal(res.status, 200);
  assert.equal(await res.text(), 'webp');
  assert.equal(calls[0].url, `${BUCKET_URL}${PICTURE.slice(1)}`);
  assert.equal(res.headers.get('cache-control'), 'public, max-age=31536000, immutable');
  assert.equal(res.headers.get('content-type'), 'image/webp');
  assert.equal(res.headers.get('etag'), '"abc"');
  assert.equal(res.headers.get('opc-request-id'), null);
});

test('everything else in the bucket stays private', async () => {
  for (const path of [
    '/',
    '/catalog/images/',
    '/catalog/originals/01kdg3v8m5x2y7z9q4r6s8t0ab/01kdg3v8m5x2y7z9q4r6s8t0cd',
    '/vendor-applications/01kdg3v8m5x2y7z9q4r6s8t0ab/pan.pdf',
    '/catalog/images/../originals/01kdg3v8m5x2y7z9q4r6s8t0ab/3/card.webp',
    '/catalog/images/%2e%2e/originals/3/card.webp',
    '/catalog/images/01kdg3v8m5x2y7z9q4r6s8t0ab/3/original.webp',
    '/catalog/images/01kdg3v8m5x2y7z9q4r6s8t0ab/0/card.webp',
    `/${PICTURE}`,
    `${PICTURE}/`
  ]) {
    const res = await ask(path);
    assert.equal(res.status, 404, path);
  }
  assert.equal(calls.length, 0);
});

test('a query string is no way around the cache', async () => {
  assert.equal((await ask(`${PICTURE}?v=1`)).status, 404);
  assert.equal(calls.length, 0);
});

test('only reading is allowed', async () => {
  for (const method of ['PUT', 'POST', 'DELETE']) {
    assert.equal((await ask(PICTURE, { method })).status, 405, method);
  }
  assert.equal(calls.length, 0);
});

test('a picture that is not there is remembered for a minute only', async () => {
  bucketAnswers(new Response('{"code":"ObjectNotFound"}', { status: 404 }));
  const res = await ask(PICTURE);
  assert.equal(res.status, 404);
  assert.equal(res.headers.get('cache-control'), 'public, max-age=60');
});

test('trouble with the bucket is never kept and never shows the secret link', async () => {
  for (const trouble of [new Response('', { status: 503 }), new Response('', { status: 401 }), new TypeError(BUCKET_URL)]) {
    bucketAnswers(trouble);
    const res = await ask(PICTURE);
    assert.equal(res.status, 502);
    assert.equal(res.headers.get('cache-control'), 'no-store');
    assert.doesNotMatch(await res.text(), /secret/);
  }
  assert.equal(logged.length, 3);
  assert.doesNotMatch(logged.join(), /secret/);
});
