# UKSF AN/PRC-163 development

## Project identity

Keep the source directory, PBO name and prefix UKSF_PRC163. The usual checkout
is P:\UKSF_PRC163. Keep the public ACRE_PRC163 and UKSF_PRC163_Battery classes,
mission interfaces, preset numbering and existing keybind IDs compatible.

## Design decisions

- One handset means one actual inventory item and one shared battery. The team
  tested a second inventory radio and rejected it. Zero mass or hiding its row
  still leaves two items. Never implement that as a fallback.
- Keep two independent lines with direct presets 01–99, Dual Watch, selected-line
  standard PTT, numbered PTT, per-line power, volume and ear routing. Internal
  ACRE endpoints must follow the handset through transfers and respawns.
- Preserve valid bindings across inventory reordering. Treat the current carrier
  as a prototype. Verify ownership, retirement and late join on a dedicated server.
- Keep other mods' source, unpacked Workshop files, private keys and local
  recovery archives outside this repository. Keep compatibility addons optional.

## Workflow

- Read DEVELOPMENT.md and inspect git status before editing. Start focused
  feature branches from develop. Keep main and baseline tags as recovery points.
  Preserve unrelated user changes. Keep behaviour changes separate from moves.
- Use the existing SQF and CfgFunctions conventions. Prefer explicit parameters,
  local variables, function-scope validation and small changes with a test case.
  Keep UI reads side-effect free. Avoid inventory scans in audio callbacks.
  Bound retries and scheduled work. Clean up handlers and stale IDs on teardown.
- Stage the committed build using tools/stage.py. Record which checks ran and
  distinguish static results from observed multiplayer behaviour. For changes
  to radio state, test both lines and an unrelated stock ACRE radio.
