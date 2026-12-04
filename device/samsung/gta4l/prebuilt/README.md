<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Imported prebuilts

This directory is gitignored. `scripts/import-reference.sh` fills it with the
stock Samsung artifacts used by the reference build:

| File | SHA-256 | Source |
|---|---|---|
| `Image.gz` | `3d3219f170c8280a01aad1c0952c4a7e0b1410c4bb730a5a552aa1062615106f` | stock Samsung kernel from the public TWRP reference |
| `dtb.img` | `df893522eb2a5a127ab328278646bf93eb61dbcc95d46fbf5e884175118255ec` | stock boot DTB |
| `dtbo.img` | `111c566dae190cdda993d9ac5b0a03fdbf49043d8a215f5bab8f9600d76db1b7` | stock recovery DTBO |

The kernel is GPLv2; the source is available from the Samsung Open Source
Release Center for the SM-T505 family. The binaries are build inputs and are
not committed. See the repository [NOTICE](../../../NOTICE) and
[CREDITS.md](../../../CREDITS.md).
