<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Pinned manifests

`scripts/fetch-twrp.sh` and `scripts/build.sh` run:

```sh
repo manifest -r -o out/manifest-pinned.xml
```

The resulting file records the exact revision of every TWRP/AOSP project used
by the build. It is the authoritative full dependency ledger and complements
[CREDITS.md](../CREDITS.md).

The manifest repository itself is pinned to
`minimal-manifest-twrp/platform_manifest_twrp_aosp` commit
`6dc117d9cbd08430daa16db2013560e1c4017fa8` (`twrp-12.1`).

Do not commit `out/manifest-pinned.xml` from a private build without reviewing
it for private paths; the project paths and revisions are public.
