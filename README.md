# CyberShield SOAR: automated alert triage

A home SOC lab that detects an SSH brute-force attack, checks the attacker's IP against threat intelligence and opens an alert for an analyst, with no manual step.

**Wazuh** (SIEM) → **Shuffle** (SOAR) → **AbuseIPDB + VirusTotal** (enrichment) → **TheHive** (alert management)

```mermaid
flowchart LR
    A[Attacker VM] -->|failed SSH logins| W[Wazuh<br/>rule 5712]
    W -->|webhook| S[Shuffle]
    S --> AB[AbuseIPDB]
    AB --> VT[VirusTotal]
    VT --> T[TheHive alert]
```

## Results

| Test | AbuseIPDB | VirusTotal | TheHive |
|---|---|---|---|
| **Live attack** from the lab's private IP | Score 0, 0 reports | 0 malicious | Alert created (`201`), about 38 s after the logged attack |
| **Simulated alert** using a public IP, `185.220.101.1` | Score 100, 480 reports in 90 days | 13 malicious | Alert created (`201`) |
| **Failure test**: no source IP, invalid keys | Failed | Failed | Alert still created (`201`) |

A private IP has no public reputation, so 0 is expected in the live test. I used the simulated alert to show enrichment with a known bad address; that IP did not attack the lab. Results are from 29 December 2026.

## How it works

**1. Attack.** [A small script](scripts/simulate-ssh-bruteforce.sh) tries to log in over SSH as 12 users that don't exist.

![Twelve failed SSH logins](screenshots/01-ssh-attack.png)

**2. Detection.** Wazuh logs each attempt as rule 5710 (level 5). After repeated attempts from one IP within two minutes it raises rule 5712 (level 10), mapped to MITRE ATT&CK **T1110 Brute Force**.

![Wazuh brute-force alerts](screenshots/03-wazuh-5712-brute-force.png)

<details>
<summary>Single attempts and full alert fields</summary>

![Wazuh rule 5710 events](screenshots/02-wazuh-5710-attempts.png)
![Fields of a 5712 alert](screenshots/04-wazuh-alert-fields.png)

</details>

**3. Orchestration and enrichment.** Wazuh sends the alert to a Shuffle webhook. Shuffle looks up the source IP on AbuseIPDB and VirusTotal, using a runner inside the lab network so it can also reach TheHive. The three globe icons are the AbuseIPDB, VirusTotal and TheHive steps, in that order.

![Shuffle workflow](screenshots/05-shuffle-workflow.png)

**4. Alert.** Shuffle creates a high-severity alert in TheHive with the lookup results in its description.

Live attack from the lab's private IP:

![Live TheHive alert with IP reputation, score 0](screenshots/07-live-alert-enriched.png)

Simulated alert with a known bad public IP:

![Simulated TheHive alert with IP reputation, score 100](screenshots/08-simulated-alert-enriched.png)

<details>
<summary>TheHive's 201 response for the live attack</summary>

![Shuffle step showing status 201](screenshots/06-shuffle-201.png)

</details>

## Lab setup

| Machine | Role |
|---|---|
| Wazuh VM (Ubuntu) | SIEM, and the target of the attack |
| TheHive VM (Docker Compose) | TheHive 6.0.0, the Shuffle runner, and the source of the attack |
| Shuffle Cloud | Workflow and webhook |

Both VMs run in VirtualBox on a laptop with 16 GB RAM, on a bridged network.

- [Wazuh integration block](config/wazuh-integration.xml)
- [Shuffle workflow](config/shuffle-workflow.md) and [TheHive request body](config/thehive-alert-body.json)
- [Problems I ran into and how they were fixed](docs/troubleshooting.md)

All keys and webhook addresses here are placeholders.

## Limitations

- With limited RAM, the SIEM server is also the target. A separate endpoint with a Wazuh agent would be more realistic.
- The workflow only creates alerts. It doesn't block the IP or open a case.
- The two lookups run one after the other, and the free API tiers have request limits.

## Next steps

- Add a Windows endpoint and more detections
- Skip the lookups for private IPs
- Attach the source IP to the alert as an observable
- Add an approved response step, such as blocking the IP

## Related project

[CyberShield SIEM](https://github.com/GodwinJoseA/CyberShield-SIEM) is my custom SOC dashboard for Wazuh.

I used Claude (AI) as an assistant for parts of the build, troubleshooting and documentation.
