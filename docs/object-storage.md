# Object Storage for dev (KAN-36)

Terraform (`modules/oci-object-storage`) creates two private buckets in compartment `kiranamart-dev`:
`kiranamart-dev-backups` (PostgreSQL dumps from k3s) and `kiranamart-dev-media` (images). Both are
`NoPublicAccess`: an anonymous URL returns 404. Always Free: 20 GB total, 50,000 API requests/month.

## Storage-only user + S3 key (console, once)

Apps and the backup job talk to the buckets through the S3-compatible API. That needs a
Customer Secret Key, which belongs to a user. Use a separate user that can only touch these two buckets
(never the terraform-ci user, never your own account).

1. Identity > Domains > Default > Groups > Create group `kiranamart-dev-storage`.
2. Users > Create user `kiranamart-dev-storage` (no email needed), add it to the group. Edit "User capabilities":
   only **Customer secret keys** on.
3. Policies (root compartment) > Create policy `kiranamart-dev-storage`:
   ```
   Allow group 'Default'/'kiranamart-dev-storage' to read buckets in compartment kiranamart-dev
   Allow group 'Default'/'kiranamart-dev-storage' to manage objects in compartment kiranamart-dev where any {target.bucket.name='kiranamart-dev-backups', target.bucket.name='kiranamart-dev-media'}
   ```
4. User > Customer secret keys > Generate. Copy the **secret** at once (shown once) and the **access key**.
5. Endpoint: `https://<namespace>.compat.objectstorage.ap-mumbai-1.oraclecloud.com`
   (namespace = Tenancy details > Object storage namespace, same as `TF_STATE_NAMESPACE`).

The key goes only into the k3s SealedSecret `object-storage-s3` (qc-gitops `docs/data-services.md`). Rotate it every 90 days.

## Check the buckets are private

```bash
curl -s -o /dev/null -w '%{http_code}\n' \
  "https://objectstorage.ap-mumbai-1.oraclecloud.com/n/<namespace>/b/kiranamart-dev-media/o/any.jpg"   # 404
```

The buckets stay private. Pictures of the shop reach customers through Cloudflare (KAN-429, `docs/image-cdn.md`);
until that is switched on, and for every other file, the backend hands out short-lived signed URLs.
