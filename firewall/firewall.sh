    #!/usr/bin/env bash
    # firewall.sh - simple rule-file driven controller (iptables)
    # Usage: firewall.sh --rules sample_rules.rules --mode dry-run|apply --backend iptables

    set -euo pipefail
    RULES=""
    MODE="dry-run"
    BACKEND="iptables"

while [[ "$#" -gt 0 ]]; do
      case "$1" in
        --rules) RULES="$2"; shift 2;;
        --mode) MODE="$2"; shift 2;;
        --backend) BACKEND="$2"; shift 2;;
        -h|--help) echo "Usage: $0 --rules <rulesfile> --mode dry-run|apply"; exit 0;;
        *) echo "Unknown arg: $1"; exit 2;;
      esac
done

if [[ -z "$RULES" ]]; then
  echo "No rules file specified. Use --rules <path>"; exit 2
fi

if [[ ! -f "$RULES" ]]; then
  echo "Rules file not found: $RULES"; exit 2
fi

apply_cmd() {
  local cmd="$1"
  if [[ "$MODE" == "dry-run" ]]; then
    echo "DRYRUN: $cmd"
  else
    echo "APPLY: $cmd"
    eval "$cmd"
  fi
}

# function to convert a rule line to iptables command
parse_rule_to_cmd() {
  local line="$1"
  # fields: ACTION CHAIN PROTOCOL SRC DST SPORT DPORT EXTRA
  read -r ACTION CHAIN PROTO SRC DST SPORT DPORT EXTRA <<<"$line"
  # build base
  local cmd="${BACKEND} -A ${CHAIN}"
  # protocol
  if [[ "$PROTO" != "all" ]]; then
    cmd+=" -p $PROTO"
  fi
  # src
  if [[ "$SRC" != "any" ]]; then
    cmd+=" -s $SRC"
  fi
  # dst
  if [[ "$DST" != "any" ]]; then
    cmd+=" -d $DST"
  fi
  # ports
  if [[ "$PROTO" == "tcp" || "$PROTO" == "udp" ]]; then
    if [[ "$DPORT" != "any" ]]; then
      cmd+=" --dport $DPORT"
    fi
    if [[ "$SPORT" != "any" ]]; then
      cmd+=" --sport $SPORT"
    fi
  fi
  # extras (like RELATED,ESTABLISHED) or interface flags
  if [[ -n "$EXTRA" ]]; then
    # support passing -i lo example (if EXTRA starts with -)
    if [[ "$EXTRA" == -* ]]; then
      cmd+=" $EXTRA"
    else
      # translate RELATED,ESTABLISHED to --match conntrack --ctstate
      if [[ "$EXTRA" == *RELATED* || "$EXTRA" == *ESTABLISHED* ]]; then
        cmd+=" -m conntrack --ctstate ${EXTRA//,/ }"
      else
        cmd+=" $EXTRA"
      fi
    fi
  fi
  # action
  case "$ACTION" in
    ACCEPT) cmd+=" -j ACCEPT";;
    DROP) cmd+=" -j DROP";;
    REJECT) cmd+=" -j REJECT";;
    *) cmd+=" -j ACCEPT";;
  esac
  echo "$cmd"
}

# flush basic chains if applying
if [[ "$MODE" == "apply" ]]; then
  echo "Applying rules: flushing INPUT/OUTPUT/FORWARD"
  sudo iptables -F || true
fi

while IFS= read -r raw; do
  line="${raw%%#*}"  # strip comments
  line="$(echo "$line" | xargs)" # trim
  if [[ -z "$line" ]]; then
    continue
  fi
  cmd=$(parse_rule_to_cmd "$line")
  apply_cmd "$cmd"
done < "$RULES"

# done
if [[ "$MODE" == "apply" ]]; then
  echo "Saving rules (iptables-save)"
  sudo iptables-save > /etc/iptables/rules.v4 || true
fi
