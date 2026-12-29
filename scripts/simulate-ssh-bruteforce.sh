#!/usr/bin/env bash
# Generates failed SSH logins for non-existent users, to trigger Wazuh rule 5712.
# Only run this against a machine you own or have permission to test.
set -u
target="${1:?Usage: $0 <target-ip> [attempts]}"
attempts="${2:-12}"

for i in $(seq 1 "$attempts"); do
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
    "fakeuser${i}@${target}" exit
done
