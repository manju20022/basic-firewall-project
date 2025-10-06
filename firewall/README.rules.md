# Rule format (sample_rules.rules)

Lines starting with '#' are comments and ignored.

Supported rule syntax (space-separated fields):
ACTION CHAIN PROTOCOL SRC DST SPORT DPORT EXTRA

Where:
- ACTION: ACCEPT | DROP | REJECT
- CHAIN: INPUT | OUTPUT | FORWARD
- PROTOCOL: tcp | udp | icmp | all
- SRC: source IP or 'any'
- DST: destination IP or 'any'
- SPORT: source port or 'any'
- DPORT: dest port or 'any'
- EXTRA: optional extra iptables matches (e.g., state RELATED,ESTABLISHED)

Example:
ACCEPT INPUT tcp any any any 22    # allow SSH
ACCEPT INPUT tcp any any any 80    # allow HTTP
DROP   INPUT tcp 203.0.113.5 any any any   # block host
