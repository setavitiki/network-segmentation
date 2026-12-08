#!/usr/bin/env bash
# Scenario 5 (midterm #2): Compromised BYOD -> FAC / identity
# An infected student laptop tries to attack managed PCs and the domain controllers. Baseline lets
# BYOD reach FAC/IDENT on any port; the final rules deny BYOD->FAC (R-31) and allow IDENT only to the
# NAC/ClearPass portal (R-30), which is not modelled in the lab, so the DC attempt is dropped.
cd "$(dirname "$0")"; . ./lib.sh
RULESET="${1:-final}"; atk=ALLOW; [ "$RULESET" = final ] && atk=BLOCK
title "Scenario 5: Compromised BYOD -> staff PC / domain controller  [$RULESET]"
hop "$atk"  byod-pc 10.10.20.10 10.10.10.10  445 "BYOD -> staff PC SMB (R-31: deny + log)"
hop "$atk"  byod-pc 10.10.20.10 10.10.105.10 445 "BYOD -> domain controller SMB (R-30: NAC portal only)"
note "Final: personal devices get filtered DNS and the NAC portal only; managed PCs and the DCs are denied."
