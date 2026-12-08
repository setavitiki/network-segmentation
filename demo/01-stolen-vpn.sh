#!/usr/bin/env bash
# Scenario 1 (post-midterm #1): Stolen VPN login -> admin zone
# A staff VPN password is phished. The attacker lands in the VPN pool and goes for the jump host,
# the one documented way into ADMIN. Baseline lets any VPN address in; the final rules let only the
# IT-Admins VPN sub-pool (10.10.250.192/26) reach the jump host (R-59); Duo MFA (R-63) is the control.
cd "$(dirname "$0")"; . ./lib.sh
RULESET="${1:-final}"; atk=ALLOW; [ "$RULESET" = final ] && atk=BLOCK
title "Scenario 1: Stolen VPN login -> jump host -> admin zone  [$RULESET]"
hop "$atk"  vpn-laptop 10.10.250.10  10.10.99.10  22   "stolen STAFF VPN (.10) -> jump host SSH"
hop "$atk"  vpn-laptop 10.10.250.10  10.10.99.10  3389 "stolen STAFF VPN (.10) -> jump host RDP"
hop ALLOW   vpn-laptop 10.10.250.200 10.10.99.10  22   "IT-Admins VPN (.200) -> jump host SSH (R-59, by design)"
note "Final: only the IT-Admins sub-pool reaches jump; a stolen staff login is dropped. Duo MFA (R-63) covers the rest."
