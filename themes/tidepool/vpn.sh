#!/usr/bin/env bash
# Prints "<iface> <ipv4>" for every connected VPN interface:
#   - OpenVPN tun/tap devices (tun0, ...), incl. kernel DCO "ovpn" type
#   - any WireGuard interface (kernel type "wireguard", whatever its name)
# Shows VPN off when no address is present.
# Runs as a polybar tail script: it re-prints the moment an address or link
# changes, so the bar updates instantly on connect / disconnect.
# Clicking an address in the bar copies it to the clipboard.

IGNORE='^(tailscale|docker|veth|br-|virbr)'   # drop "tailscale|" to show tailscale0 too

render() {
  local out="" ifc addr
  local LABEL='#79C9C0' ICON=$'\U000F099D'   # Tidepool seafoam, nf-md-shield_lock
  while read -r ifc; do
    [[ -z $ifc || $ifc =~ $IGNORE ]] && continue
    addr=$(ip -4 -o addr show dev "$ifc" 2>/dev/null | awk '{split($4,a,"/"); print a[1]; exit}')
    [[ -z $addr ]] && continue
    [[ -n $out ]] && out+="   "
    out+="%{A1:printf %s $addr | xclip -selection clipboard:}%{F$LABEL}%{T3}$ICON%{T-} $ifc%{F-} $addr%{A}"
  done < <({ ip -o link show dev tun0; ip -o link show type wireguard; ip -o link show type tun; ip -o link show type ovpn; } 2>/dev/null \
            | awk -F': ' '{sub(/@.*/,"",$2); print $2}' | sort -u | awk '$0=="tun0" {print; next} {a[++n]=$0} END {for(i=1;i<=n;i++) print a[i]}')
  # nothing up: show a dim "VPN off" placeholder instead of hiding the slot
  [[ -z $out ]] && out="%{F#A4B2B5}%{T3}"$'\U000F099E'"%{T-} VPN off%{F-}"
  printf '%s\n' "$out"
}

last=$(render); printf '%s\n' "$last"
while :; do
  while read -r _; do
    cur=$(render)
    [[ $cur != "$last" ]] && { last=$cur; printf '%s\n' "$cur"; }
  done < <(ip monitor link address 2>/dev/null)
  sleep 2   # ip monitor exited; retry
done
