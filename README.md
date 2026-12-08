# Firestore MCID Reader

A server-side Google Tag Manager template from Duga Digital.

Documentation still to be written. This template has not yet been reviewed for the Community Template Gallery.

## Setup

1. Turn on Firestore (Native mode) in your Google Cloud project.
2. Give the server container's service account the **Cloud Datastore Viewer** role on that project, so the template can read from Firestore. On Cloud Run this is the Cloud Run service's own service account. On other hosts (for example Stape or Addingwell) it is the service account whose key is set through `GOOGLE_APPLICATION_CREDENTIALS`.
3. In the template, enter your project ID in **GCP Project ID** and your collection in **Firestore collection ID**.

If the service account has no access, the template doesn't show an error in the GTM interface. The request fails and the failure is only logged in the server container's console.

## Licence

Apache 2.0. See [LICENSE](LICENSE).
