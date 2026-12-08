# PR: Add LEG/BYOD/QUAR zones, match the final diagram, add the attack demo

Branch: `feature/new-zones-and-demo`

## What changed and why

### 1. Addressing now matches the final diagram
- The link between the two firewalls is now **172.16.0.0/30** (edge-fw `.1`, core-fw `.2`) with
  static routes, as the diagram's transit label shows. It was `10.10.255.0/30`.
- The VPN-side interface on edge-fw is now **10.10.250.1** (was `.254`); `vpn-laptop`'s default
  route follows it. The VPN pool stays `10.10.250.0/24`, IT-Admins `10.10.250.192/26`.

### 2. Three new zones (baseline + final)
Added to `campus.clab.yml`: VLAN sub-interfaces on core-fw, the campus-switch trunk and access
ports, nodes and links for:

| Zone | VLAN | Subnet | Nodes |
| ---- | ---- | ------ | ----- |
| BYOD | 20 | 10.10.20.0/24 | `byod-pc` .10 |
| QUAR | 40 | 10.10.40.0/24 | `quar-pc` .10 |
| LEG  | 70 | 10.10.70.0/24 | `leg-app` .10, `leg-db` .11 |

Rules added with IDs matching *Firewall Rules: Campus Network Segmentation*:
- **Final** (`rules/core-final.nft`): R-29/R-31 (BYOD), R-33/R-34 (QUAR), R-38/R-39/R-40 (LEG) —
  only documented dependencies allowed, everything else denied and logged.
  (`rules/edge-final.nft`): R-07 (BYOD web 80/443), R-11 (LEG never faces the Internet),
  R-17 (QUAR no Internet).
- **Baseline** (`rules/core-baseline.nft`): loose any-port allows for the three zones, matching the
  v0 "allow any port" starting point the attacks were traced against.

The lab uses **PostgreSQL 5432** where the design has Oracle 1521 (R-40), consistent with the
existing records-db stand-in.

### 3. Attack demo (`demo/`)
Six scenarios — the three from the v0 design and the three from v1 — scripted so each **succeeds on
the baseline rules and is blocked on the final rules**. `demo/run-demo.sh` loads each ruleset and
runs all six, printing one PASS/FAIL report. See `demo/README.md`.

### 4. Build fix (`images/dc/Dockerfile`)
Added `samba-ad-provision`. On Ubuntu 24.04 the AD schema files were split out of `samba-ad-dc`;
without this package `samba-tool domain provision` fails and dc1 never comes up.

## Simulation implementation

Each scenario sends single-packet probes with `nmap -Pn` from the attacker's foothold node to one
`host:port`, and reads the port state — which reflects the firewalls, not the running services:

- **open / closed** → the SYN reached the host → firewalls **ALLOWED** the path.
- **filtered** → the SYN was dropped → firewalls **BLOCKED** it.

Every hop declares what it expects on the ruleset under test, so each line is `PASS`/`FAIL`. Source
identity is set explicitly with `nmap -S` where a rule depends on it (e.g. a stolen *staff* VPN
address vs. the IT-Admins sub-pool). A few hops stay allowed on the final rules by design — AD ports
to a DC (R-19), the legacy host's one DB dependency (R-40), IT-Admins to the jump host (R-59); those
are where Duo MFA, the bulk-LDAP alert and session recording apply, not the firewall.

Captured run: `demo/SIMULATION_OUTPUT.txt` — **32/32 hops behaved as intended (0 FAIL)**.

## How to verify

```bash
./lab.sh build      # first time (or after the Dockerfile change)
./lab.sh up
./demo/run-demo.sh  # baseline first, then final
```
