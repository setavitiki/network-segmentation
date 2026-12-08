#!/usr/bin/env bash
# Scenario 3 (post-midterm #3): Compromised building vendor -> identity zone
# A hijacked HVAC controller tries to pivot off the building network. Baseline lets BLDG into IDENT
# and FAC on any port; the final rules deny both (R-36, R-37) and a hit moves the controller to QUAR.
cd "$(dirname "$0")"; . ./lib.sh
RULESET="${1:-final}"; atk=ALLOW; [ "$RULESET" = final ] && atk=BLOCK
title "Scenario 3: Compromised HVAC controller -> DCs / staff PCs  [$RULESET]"
hop "$atk"  hvac 10.10.50.100 10.10.105.10 389 "HVAC controller -> domain controller LDAP (R-36)"
hop "$atk"  hvac 10.10.50.100 10.10.10.10  445 "HVAC controller -> staff PC SMB (R-37)"
note "Final: a building controller has no path to IDENT or FAC; either attempt is denied, logged and alerted."
