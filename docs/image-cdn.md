# Pictures of the shop through Cloudflare (KAN-429)

```
browser -> Cloudflare cache -> Worker kiranamart-dev-images (only on a cache miss) -> bucket kiranamart-dev-media, catalog/images/
```

No domain is needed: Cloudflare gives the free address `https://kiranamart-dev-images.<name>.workers.dev`.
The bucket stays private. Originals and KYC files are never served. Code: `modules/image-cdn`.

Nothing is created until the variable `CLOUDFLARE_ACCOUNT_ID` is set, so merging the PR alone changes nothing.

## 1. By hand, once

1. Cloudflare dashboard > **Workers & Pages**. The first visit asks for a **workers.dev subdomain**. Choose a name, for
   example `kiranamart`. It is part of every picture address, so don't change it later.
   On the same page, copy the **Account ID**.
2. Cloudflare > My Profile > **API Tokens** > the token of Terraform > Edit. Keep the Zone permission and add
   **Account > Workers Scripts > Edit**, with only your account under Account Resources. Save. The token keeps its value,
   so the GitHub secret `CLOUDFLARE_API_TOKEN` stays as it is. Only if you create a new token, update the secret.
3. GitHub > qc-infra-terraform > Settings > Secrets and variables > Actions > **Variables**: `CLOUDFLARE_ACCOUNT_ID` =
   the Account ID. It is not a secret.

## 2. Create it

Open a PR, or run the workflow of `main` again. "Plan (dev)" must show exactly three new resources and nothing that is
changed or destroyed:

```
module.image_cdn[0].oci_objectstorage_preauthrequest.images
module.image_cdn[0].cloudflare_workers_script.images
module.image_cdn[0].cloudflare_workers_script_subdomain.images
```

Merge, then approve "Apply (dev)".

## 3. Check

```bash
CDN=https://kiranamart-dev-images.<name>.workers.dev
curl -s -o /dev/null -w '%{http_code}\n' "$CDN/"                               # 404: only pictures are answered
curl -s -o /dev/null -w '%{http_code}\n' "$CDN/vendor-applications/check.txt"  # 404: other folders are closed
```

Then switch the backend to it: qc-gitops `docs/product-photos.md`.

## Good to know

| Subject | Rule |
|---|---|
| Cache | 200 = one year, in the browser and at Cloudflare. 404 = one minute. Trouble with the bucket = 502, never kept |
| New picture | A new crop or file gets a new address, so an old copy is never shown |
| Take a picture down | Deleting it in the admin web is not enough: the backend removes the file a day later, and Cloudflare may keep its copy for a year. After the file is gone, empty the cache: every new version of the Worker starts with an empty one. Change a comment in `worker.js`, PR, apply. Browsers that have the picture keep it |
| Free limit | 100,000 requests a day for the whole Cloudflare account, cache hits count too. After that pictures fail (error 1027) until midnight UTC. Enough for dev. **Before real customers: Workers paid plan or own domain** |
| Link to the bucket | Ends on 31 December 2028. Before that, set a later `bucket_link_expires` in the module: Terraform makes the new link, puts it in the Worker, then removes the old one |
| User `terraform-ci` | Made the link. If the user is deleted or loses its rights, the link stops. Rotating its API key does no harm |
| Secrets | The link is in the Terraform state (private bucket) and in the Worker. The workflows hide it in their logs. Never print the state in a PR |

## Trouble

| You see | Reason |
|---|---|
| Apply: Cloudflare `10000` or `403` | the token has no "Workers Scripts > Edit", or not for this account |
| Apply: a message about a `workers.dev` subdomain | step 1.1 was not done |
| 502 for every picture | the link to the bucket ended or was removed. Run the apply workflow again; still 502 = give the module a new `bucket_link_expires` |
| `cf-cache-status` is never `HIT` | three calls to the same address from the same place; look at Workers & Pages > the Worker > Settings > Cache |

## Switch it off

First empty `CATALOG_MEDIA_URL` in qc-gitops, then delete the variable `CLOUDFLARE_ACCOUNT_ID` and apply. Nothing in
the bucket changes.
