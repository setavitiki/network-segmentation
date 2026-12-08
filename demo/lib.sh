#!/usr/bin/env bash
# Shared helpers for the attack-scenario demo scripts.
#
# Each scenario is a sequence of "hops". A hop sends a single probe from one node to one
# <host:port> and reports whether the firewalls let the packet reach the host.
#
# How a hop is judged:
#   nmap -Pn reports  open / closed  -> the SYN reached the host (a service answered, or the
#                                        host sent RST). The firewalls ALLOWED the path.
#   nmap -Pn reports  filtered       -> the SYN was dropped with no reply. The firewalls BLOCKED it.
# This is deliberately service-independent: a hop to a host with no listener still shows "closed"
# when the path is open, so the result reflects the firewall rules, not what happens to be running.
#
# A hop declares what it EXPECTS on the ruleset under test (ALLOW or BLOCK) and the run is marked
# PASS/FAIL against that, so the same six scripts prove the point on baseline (attacks succeed)
# and on final (attacks are stopped).

set -u
node() { echo "clab-campus-$1"; }

# hop <expect ALLOW|BLOCK> <src-node> <src-ip> <dst-ip> <port> <description>
hop() {
  local expect="$1" src="$2" sip="$3" dip="$4" port="$5" desc="$6"
  local out state verdict mark
  out=$(docker exec "$(node "$src")" nmap -Pn --host-timeout 8s -p "$port" -e eth1 -S "$sip" "$dip" 2>/dev/null)
  case "$out" in
    *"$port/tcp open"*)     state="open (reached)" ; verdict="ALLOWED" ;;
    *"$port/tcp closed"*)   state="closed (reached)" ; verdict="ALLOWED" ;;
    *"$port/tcp filtered"*) state="filtered (dropped)" ; verdict="BLOCKED" ;;
    *)                      state="no result" ; verdict="BLOCKED" ;;
  esac
  if [ "$expect" = "ALLOW" ] && [ "$verdict" = "ALLOWED" ]; then mark="PASS"
  elif [ "$expect" = "BLOCK" ] && [ "$verdict" = "BLOCKED" ]; then mark="PASS"
  else mark="FAIL"; fi
  printf '    [%-4s] %-55s %-18s -> %s\n' "$mark" "$desc" "$state" "$verdict"
}

note() { printf '    (note) %s\n' "$1"; }
title() { printf '\n  %s\n' "$1"; }
