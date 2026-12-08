#!/usr/bin/env bash
# Scenario 6 (midterm #3): Quarantine fails to contain a flagged device
# A device NAC has flagged sits in QUAR and tries to reach identity and data. Baseline lets QUAR into
# CORE/IDENT on any port; the final rules deny IDENT (R-34) and allow only remediation DNS in CORE
# (R-33; the patch server is not modelled in the lab), so quarantine actually isolates the device.
cd "$(dirname "$0")"; . ./lib.sh
RULESET="${1:-final}"; atk=ALLOW; [ "$RULESET" = final ] && atk=BLOCK
title "Scenario 6: Quarantined device -> domain controller / records DB  [$RULESET]"
hop "$atk"  quar-pc 10.10.40.10 10.10.105.10 389 "QUAR -> domain controller LDAP (R-34: deny)"
hop "$atk"  quar-pc 10.10.40.10 10.10.100.10 22  "QUAR -> Core services host, non-DNS port (R-33: remediation DNS only)"
note "Final: a quarantined device reaches remediation DNS and nothing else; the path to identity and Core services is gone."
