# image-cdn

Product, category and brand pictures through Cloudflare without an own domain (KAN-429).

```
browser -> Cloudflare cache -> Worker "<name>" (only on a cache miss) -> private OCI bucket, one folder
```

- `oci_objectstorage_preauthrequest`: a link that can read one folder of the bucket. No list, no write. The bucket stays private.
- `cloudflare_workers_script`: `worker/worker.js`, with the link as a secret and Workers Cache on.
- Only `/catalog/images/<image>/<revision>/(thumb|card|full).webp` is answered. Everything else is 404 without a call to the bucket.

Tests: `node --test modules/image-cdn/worker/worker.test.mjs` and
`terraform -chdir=modules/image-cdn init -backend=false && terraform -chdir=modules/image-cdn test` (no cloud needed).
Setup and operation: `docs/image-cdn.md`.
