#!/usr/bin/env bash
# Scenario 2 (post-midterm #2): Phished staff PC -> records / payment systems
# Malware on a staff PC reuses the user's session. Baseline lets FAC reach RSTR on any port; the
# final rules allow only TCP 443 to the Banner app (R-20), payments only for the Finance group,
# and AD ports to the domain controllers (R-19) stay open by design (detected, not blocked).
cd "$(dirname "$0")"; . ./lib.sh
RULESET="${1:-final}"; atk=ALLOW; [ "$RULESET" = final ] && atk=BLOCK
title "Scenario 2: Phished staff PC -> records DB / payments / DCs  [$RULESET]"
hop "$atk"  staff-pc 10.10.10.10 10.10.110.20 5432 "staff PC -> records DB directly (R-20: no DB port)"
hop "$atk"  staff-pc 10.10.10.10 10.10.110.30 443  "staff PC -> payment portal, non-Finance (R-20: Finance only)"
hop ALLOW   staff-pc 10.10.10.10 10.10.105.10 445  "staff PC -> domain controller AD port (R-19, by design)"
note "Final: Banner is 443-only, payments are Finance-group-only; the DC path stays open but is where detection (bulk-LDAP alert, Duo) applies."
