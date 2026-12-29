# Problems I ran into

| Symptom | Cause | Fix |
|---|---|---|
| Wazuh detected the logins, but nothing reached Shuffle | Wazuh's `shuffle.py` integration skips rule 5710 | Forward 5712, the brute-force rule that builds on 5710 |
| Shuffle runs stayed on EXECUTING | The runner (Orborus) blocked at startup while pulling a pipeline image I didn't need | Recreate it with `SHUFFLE_SKIP_PIPELINES=true` and `SHUFFLE_PIPELINE_ENABLED=false` |
| Slow first run of a new app | The app image was downloading on a slow connection | Run `docker pull` for the image first, e.g. `frikky/shuffle:http_1.4.0` |
| The run said FINISHED, but there was no alert | TheHive had answered `400`: the JSON body was in the Headers field | Move it to Body, and check each step's own HTTP status, not only the run status |
| Runner offline and `docker` commands hanging | The VM had frozen. The kernel log showed CPU stalls, probably from laptop sleep or load (not confirmed) | Reboot the VM, keep the laptop plugged in and turn sleep off |
| VMs lost their network | They were bridged to Ethernet while the laptop was on Wi-Fi | Bridge both VMs to the adapter in use |
