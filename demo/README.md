# Attack-scenario demo

Six attack scenarios from the project — the three traced on the v0 design and the three on v1 —
re-run against the lab so you can watch each one **succeed on the loose baseline rules** and get
**blocked on the final rules**. This is the demo behind slide 9 ("Attack Simulations & Demo").

## Run it

```bash
./lab.sh up                 # start the lab (see the top-level README for setup)
./demo/run-demo.sh          # baseline first, then final; prints one report
```

Run a single ruleset or a single scenario:

```bash
./demo/run-demo.sh final
./demo/06-quarantine.sh baseline
```

A captured run is saved in [`SIMULATION_OUTPUT.txt`](SIMULATION_OUTPUT.txt).

## The six scenarios

| # | Script | Attack | Stopped on final by |
| - | ------ | ------ | ------------------- |
| 1 | `01-stolen-vpn.sh` | Stolen staff VPN login reaches the jump host | R-59 (only the IT-Admins VPN sub-pool), Duo MFA R-63 |
| 2 | `02-phished-staff.sh` | Phished staff PC hits the records DB and payments | R-20 (Banner 443 only; payments Finance-group only) |
| 3 | `03-building-vendor.sh` | Hijacked HVAC controller pivots to DCs / staff PCs | R-36, R-37 (deny + log + move to QUAR) |
| 4 | `04-legacy-host.sh` | Legacy host reaches restricted data on any port | R-39 / R-40 (only LDAP/SMB to dc1 and 5432 to records DB) |
| 5 | `05-byod.sh` | Compromised BYOD attacks managed PCs and DCs | R-31 (deny to FAC), R-30 (NAC portal only) |
| 6 | `06-quarantine.sh` | Quarantined device still reaches identity / core | R-34 (deny to IDENT), R-33 (remediation DNS only) |

## How a hop is judged

Each scenario sends single-packet probes with `nmap -Pn` from one node to one `host:port` and reads
the port state, which reflects the firewalls, not what service happens to be running:

- **open** or **closed** → the SYN reached the host (a service answered, or the host replied RST).
  The firewalls **ALLOWED** the path.
- **filtered** → the SYN was dropped with no reply. The firewalls **BLOCKED** it.

Every hop declares what it expects on the ruleset under test (`ALLOW` or `BLOCK`), so each line is
marked `PASS` / `FAIL`. Source identity matters for some rules (for example a stolen *staff* VPN
address vs. the IT-Admins sub-pool), so the probes set the source address explicitly with `nmap -S`.

A few hops are **allowed by design on the final rules too** — the AD ports to a domain controller
(R-19), the legacy host's one database dependency (R-40), the IT-Admins path to the jump host
(R-59). Those are shown as ALLOWED on both rulesets: the firewall is not where they are stopped;
Duo MFA, the bulk-LDAP alert and session recording are the controls that cover them.

## Lab stand-ins

The lab builds the critical parts of the design, not the whole campus. Some destinations named in
the rules (ClearPass, the patch / file / print servers) are not modelled, so the matching allows
(R-30, R-33, R-38, R-60) have no live target here and the demo shows the deny-by-default result for
those paths. DNS (`dns`, 10.10.100.10) stands in for the Umbrella appliance and PostgreSQL 5432
stands in for the Oracle database (1521) on the records host, as in the top-level README.
