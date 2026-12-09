# AGENTS.md

This repo is a NixOS configuration: Nix flakes, NixOS modules and home-manager, plus the documentation of that system. Documentation stays minimal: English only, installation instructions only, no elaborate explanations.

## Rules

- Work directly. Don't ask for verification unless asked.
- Don't change `stateVersion`. Don't add heavy dependencies without justification.
- Don't modify anything outside the repo. Never run `nixos-rebuild switch`, `home-manager switch`, or disk tools on the host.
- Test with `nix build` or `nix flake check`.
- Push directly to `master`. Run `git pull --ff-only` before pushing. Never force-push or rewrite published history.
- Keep commits small. Write the whole message in English. The title starts with the change type (`Fix`, `Bug`, `Improvement`, `Feature`…) and only the title carries it: `Fix: dock reappears in focus mode`. The body, if any, has at most two paragraphs. No trailers: no `Co-Authored-By`, no `Claude-Session`, no session links.
- Keep `deadnix` and `statix` clean. Delete dead code; don't comment it out.
- Documentation (this file included) is in English and stays minimal.
- Keep only NixOS/Nix. No Slint, HTML, CSS, or QML.
