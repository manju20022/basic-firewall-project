    # Report — Basic Firewall Project

## Objective
Provide a minimal, auditable, and safe firewall controller to learn how textual rules translate to iptables commands.

## Design
- Rule file format: simple, human readable. Each non-comment line is a rule.
- Modes: `dry-run` (print commands) and `apply` (run commands as root).
- Safety: dry-run by default in tests; real apply requires sudo.

## Example use cases
- Lab testing of network access control
- Teaching mapping of firewall rules to iptables

## Testing
Run `test/test_dryrun.sh` to see planned commands without changing system state.

## Limitations & Future Work
- No persistent rule storage across reboots (recommend creating systemd unit shown). 
- Consider adding nftables backend, unit tests, and automated rollback on failure.

## Ethical note
Use only on machines you own or have permission to configure.
