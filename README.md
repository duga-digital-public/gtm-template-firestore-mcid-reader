# Firestore MCID Reader

A server-side Google Tag Manager variable from Duga Digital.

## How it works

For each item in `ecommerce.items`, the variable builds an `idvariant` key from the item ID and variant (for example `123-red`). It looks up the Firestore document with that `idvariant` and returns a JSON string of the matches:

```json
[{"idvariant": "123-red", "mcid": "MERCH-1"}]
```

It returns `null` when nothing matches. Use the output as the **Merchant product ID map** in the [Data Manager API Conversions tag](https://github.com/duga-digital-public/gtm-template-dm-api-conversions).

The item ID, item variant and merchant ID field names can be changed in the template; they default to `item_id`, `item_variant` and `mcid`.

## Setup

1. Turn on Firestore (Native mode) in your Google Cloud project.
2. Give the server container's service account the **Cloud Datastore Viewer** role on that project, so the template can read from Firestore. On Cloud Run this is the Cloud Run service's own service account. On other hosts (for example Stape or Addingwell) it is the service account whose key is set through `GOOGLE_APPLICATION_CREDENTIALS`.
3. In the template, enter your project ID in **GCP Project ID** and your collection in **Firestore collection ID**.

If the service account has no access, the template doesn't show an error in the GTM interface. The request fails and the failure is only logged in the server container's console.

## Licence

Apache 2.0. See [LICENSE](LICENSE).
