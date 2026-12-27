// Image CDN (KAN-429): Cloudflare in front of the private media bucket.
//
//   browser -> Cloudflare cache -> this Worker (only when the picture is not in the cache) -> bucket
//
// Only the shop sizes go out. Everything else in the bucket (originals, KYC files of vendors, imports) stays private
// twice: here by the path, and in Oracle because the link in BUCKET_URL opens the folder catalog/images only.
// The backend writes the files: qc-backend docs/media-library.md.

const PICTURE = /^\/catalog\/images\/[0-9a-z]{26}\/[1-9][0-9]{0,9}\/(thumb|card|full)\.webp$/;

/** A new crop or picture gets a new address, so a picture never changes and may be kept for a year. */
const KEEP_FOR_EVER = 'public, max-age=31536000, immutable';
/** Not there: remember it for a minute, so a wrong address can't send every request to the bucket. */
const KEEP_A_MINUTE = 'public, max-age=60';
const BUCKET_TIMEOUT_MS = 10_000;

const answer = (status, text, cacheControl, headers = {}) =>
  new Response(`${text}\n`, {
    status,
    headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': cacheControl, ...headers }
  });

const pictureHeaders = (fromBucket) => {
  const headers = new Headers({
    'Content-Type': 'image/webp',
    'Cache-Control': KEEP_FOR_EVER,
    'X-Content-Type-Options': 'nosniff',
    // Any of our websites and apps may show it.
    'Access-Control-Allow-Origin': '*',
    'Cross-Origin-Resource-Policy': 'cross-origin'
  });
  for (const name of ['Content-Length', 'ETag', 'Last-Modified']) {
    const value = fromBucket.get(name);
    if (value) headers.set(name, value);
  }
  return headers;
};

export default {
  /** @param {Request} request @param {{ BUCKET_URL: string }} env */
  async fetch(request, env) {
    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return answer(405, 'Method not allowed', 'no-store', { Allow: 'GET, HEAD' });
    }

    const { pathname, search } = new URL(request.url);
    // "?anything" would be a new cache entry each time, and so a way around the cache.
    if (search !== '' || !PICTURE.test(pathname)) {
      return answer(404, 'Not found', KEEP_A_MINUTE);
    }

    let fromBucket;
    try {
      fromBucket = await fetch(env.BUCKET_URL + pathname.slice(1), {
        method: request.method,
        signal: AbortSignal.timeout(BUCKET_TIMEOUT_MS)
      });
    } catch (error) {
      console.error('bucket not reached', error?.name);
      return answer(502, 'Picture not available', 'no-store');
    }

    if (fromBucket.status === 404) return answer(404, 'Not found', KEEP_A_MINUTE);
    if (fromBucket.status !== 200) {
      // Never the address: it has the secret link in it.
      console.error('bucket answered', fromBucket.status);
      return answer(502, 'Picture not available', 'no-store');
    }

    return new Response(fromBucket.body, { headers: pictureHeaders(fromBucket.headers) });
  }
};
