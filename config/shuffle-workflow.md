# Shuffle workflow: CyberShield - Alert Triage

The workflow is described here instead of exported, because an export would include the API keys stored in the steps.

`Webhook_1 → Change Me → AbuseIPDB → VirusTotal → Create_TheHive_Alert`

"Change Me" is Shuffle's default starter step. The last three steps use the HTTP app (1.4.0) and run on the local runner.

| Step | Method | URL | Headers |
|---|---|---|---|
| AbuseIPDB | GET | `https://api.abuseipdb.com/api/v2/check?ipAddress=<source IP>&maxAgeInDays=90` | `Accept: application/json`, `Key: YOUR_ABUSEIPDB_KEY` |
| VirusTotal | GET | `https://www.virustotal.com/api/v3/ip_addresses/<source IP>` | `Accept: application/json`, `x-apikey: YOUR_VIRUSTOTAL_KEY` |
| Create_TheHive_Alert | POST | `http://<thehive-ip>:9000/thehive/api/v1/alert` | `Content-Type: application/json`, `Authorization: Bearer YOUR_THEHIVE_KEY` |

- The source IP comes from `$exec.all_fields.data.srcip`.
- [`thehive-alert-body.json`](thehive-alert-body.json) is the base request body. The enriched version adds an "IP reputation" section to `description` with each lookup's HTTP status, the AbuseIPDB score, report count and country, and the VirusTotal detection counts.
- If a lookup fails, or the alert has no source IP, the TheHive alert is still created.
