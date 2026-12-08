#!/usr/bin/env bash
# Scenario 4 (midterm #1): Internet-exposed legacy host -> restricted data
# The legacy app server is the foothold. Baseline lets LEG reach IDENT/RSTR on any port; the final
# rules allow only its documented dependencies: LDAP/SMB to dc1 (R-39) and the records DB on 5432
# (R-40; Oracle 1521 in the design). Everything else is denied; LEG never faces the Internet (R-11).
cd "$(dirname "$0")"; . ./lib.sh
RULESET="${1:-final}"; atk=ALLOW; [ "$RULESET" = final ] && atk=BLOCK
title "Scenario 4: Legacy host -> domain controller / records DB  [$RULESET]"
hop ALLOW   leg-app 10.10.70.10 10.10.110.20 5432 "legacy app -> records DB 5432 (R-40, documented dependency)"
hop "$atk"  leg-app 10.10.70.10 10.10.110.20 22   "legacy app -> records DB on another port (R-40: 5432 only)"
hop "$atk"  leg-app 10.10.70.10 10.10.110.10 443  "legacy app -> Banner app (R-40: records DB only)"
hop "$atk"  leg-app 10.10.70.10 10.10.105.10 3389 "legacy app -> domain controller RDP (R-39: LDAP/SMB only)"
note "Final: the legacy host keeps only its two named dependencies; broad pivoting into RSTR/IDENT is dropped."
