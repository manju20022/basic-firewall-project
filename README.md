# Basic Firewall Project — Cyber365

A small, safe, and well-documented **basic firewall** project intended for learning and lab use.
It provides a simple rule-file driven firewall controller that can run in either **apply** mode
(actually configures iptables/nft via shell commands) or **dry-run** mode (prints commands only — safe).

**Important:** This project is designed for Linux (Debian/Ubuntu/Kali). Do **not** run 'apply' mode on production systems.
Use it inside a VM or lab environment where you have full control.

## What's included
- `firewall/` — controller scripts (bash + Python helper)
  - `firewall.sh` — main controller (bash)
  - `firewallctl.py` — optional Python helper for reading rules and producing iptables commands
  - `sample_rules.rules` — example rule set (allow SSH, allow established, block specific IP)
  - `README.rules.md` — rule specification format
  - `firewall.service` — sample systemd unit (optional)
- `test/` — simple non-destructive tests and example outputs
  - `test_dryrun.sh` — runs dry-run to show commands (no sudo required)
- `REPORT.md` — short project report and testing guidance
- `LICENSE`, `.gitignore`, `CONTRIBUTING.md`

## Quick start (dry-run recommended first)
```bash
# show planned commands without applying anything (safe)
bash firewall/firewall.sh --rules firewall/sample_rules.rules --mode dry-run

# to actually apply rules (requires sudo/root) - use with caution
sudo bash firewall/firewall.sh --rules firewall/sample_rules.rules --mode apply
```

## Notes
- The controller supports two backends: `iptables` (default) and `nft` (not implemented fully — placeholder).
- The rule language is intentionally simple; it's a learning tool for how firewall rules map to commands.
