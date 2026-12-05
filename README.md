<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# TWRP device tree for Samsung Galaxy Tab A7 10.4 (2020)

Community TWRP 12.1 reconstruction for:

- `gta4l` — SM-T505, SM-T505N, SM-T507 (LTE)
- `gta4lwifi` — SM-T500 (Wi-Fi)

Not affiliated with Samsung, TeamWin, LineageOS or the original port authors.

## Build

```sh
scripts/fetch-reference.sh
scripts/import-reference.sh
export TWRP_DIR="$HOME/twrp-12.1"
scripts/fetch-twrp.sh

VARIANT=gta4l scripts/build.sh
# or: VARIANT=gta4lwifi scripts/build.sh
```

The GitHub Actions workflow builds the variant you select: `gta4l`,
`gta4lwifi` or both. Full TWRP compile is a CI step; the static reconstruction
checks already pass.

## Documentation

- Build: [docs/build.md](docs/build.md)
- Validation: [docs/validation.md](docs/validation.md)
- Flashing safety: [docs/flashing.md](docs/flashing.md)
- Public hosting: [docs/hosting.md](docs/hosting.md)
- Sources: [CREDITS.md](CREDITS.md), [docs/provenance.md](docs/provenance.md)
- License: [LICENSE](LICENSE), [NOTICE](NOTICE)
- Agent and contributor rules: [AGENTS.md](AGENTS.md)
