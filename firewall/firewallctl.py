#!/usr/bin/env python3
"""firewallctl.py - helper to read rule file and print iptables commands (dry-run)
Usage: python3 firewallctl.py firewall/sample_rules.rules
"""
import sys
def parse_line(line):
    parts = line.split()
    return parts
def to_cmd(parts):
    # simple mapping similar to shell controller
    ACTION, CHAIN, PROTO, SRC, DST, SPORT, DPORT = parts[:7]
    cmd = ['iptables', '-A', CHAIN]
    if PROTO != 'all':
        cmd += ['-p', PROTO]
    if SRC != 'any':
        cmd += ['-s', SRC]
    if DST != 'any':
        cmd += ['-d', DST]
    if PROTO in ('tcp','udp') and DPORT != 'any':
        cmd += ['--dport', DPORT]
    cmd += ['-j', ACTION]
    return ' '.join(cmd)
def main():
    if len(sys.argv) < 2:
        print('Usage: firewallctl.py <rulesfile>'); sys.exit(2)
    with open(sys.argv[1], 'r') as fh:
        for raw in fh:
            if raw.strip().startswith('#') or not raw.strip():
                continue
            parts = parse_line(raw.split('#')[0].strip())
            print(to_cmd(parts))
if __name__ == '__main__':
    main()
