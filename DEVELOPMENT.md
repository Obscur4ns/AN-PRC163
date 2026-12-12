# Working on UKSF_PRC163

Use one checkout at `P:\UKSF_PRC163`. The folder, public classes and PBO prefix
stay the same across branches. No version suffix is needed.

| Git reference | Purpose |
| --- | --- |
| main | Original default branch, unchanged during preparation |
| baseline/main-2026-12-12 | Tag for 0b700a0, the rack implementation |
| baseline/working-2026-12-12 | Tag for d16340f, the working carrier snapshot |
| baseline/carrier-2026-12-12 | Branch retaining that working snapshot |
| develop | Integration branch starting at the carrier snapshot |

Use short-lived feature branches from develop. Create each as work starts.
Compare changes against develop before merging. Neither baseline tag implies a
tested release. To inspect a baseline without changing your working files, run
`git diff baseline/working-2026-12-12..develop` or stage that tag below.

## Prepare a build

Run from the repository root with Python 3.10+ and Git on PATH. Choose a fresh
destination outside the checkout. The tool exports committed files only, checks
the prefix, function registrations and numbered ID sequence, then records the
commit and SHA-256 hashes beside the source. Local edits are excluded.

```powershell
git status --short --branch
python tools/stage.py "P:\PRC163-builds\trial-001"
```

For comparison, append `--ref baseline/working-2026-12-12` or
`--ref baseline/main-2026-12-12`. The original rack snapshot defines 500 IDs.
The carrier snapshot defines 512. Keep each run separate.

1. In Mikero pboProject, select the exported UKSF_PRC163 folder. Keep the
   original P drive mounted for absolute dependency paths. Ensure that any
   absolute project paths resolve to the same revision as the export.
2. Use a separate local test mod destination. Check the output is
   `addons\UKSF_PRC163.pbo` with prefix `UKSF_PRC163`. Exclude workflow files
   from the PBO. Retain the licence and notices with the distribution.
3. Keep a copy of the manifest, pboProject settings, build log, PBO hash and
   dependency versions for each trial. Use one PRC-163 implementation per
   launcher preset. Load the same build on server and clients.
4. Check RPT files, then follow the README multiplayer checklist. A clean
   export is not a packing or runtime test. The initial HEMTT 1.21.0 check
   reported 732 dialog expression diagnostics. The baseline preserves these
   expressions until a separate fix can be verified in Arma.

## First comparisons

Start with no radio, one handset, then two. Record carrier and ID counts, handler
counts, UI refresh cost and profile saves. Check the raw loadout for one item per
handset. Change inventory order, drop and recover the radio, transfer it to a
peer, reconnect and join late. Verify separate audio settings with listeners.
Exercise both PTT paths, Dual Watch, Zeus takeover and delayed battery loading.
Known risks include the missing reverse lookup in dualWatchAvailability, nested
exits in isPairHealthy and saves before load acknowledgement. Capture failures
before changing behaviour.
