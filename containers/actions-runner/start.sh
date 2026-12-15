#!/bin/bash
set -euo pipefail

cd /home/podman/actions-runner
url="https://github.com/${REPO:?missing owner/repository}"

# Pass the PAT over stdin to keep it out of curl's command line.
registration_token=$(
  printf 'Authorization: Bearer %s\n' "${TOKEN:?missing registration credential}" |
    curl --fail --silent --show-error --max-time 30 --request POST \
      --header @- "https://api.github.com/repos/${REPO}/actions/runners/registration-token" |
    jq -er '.token | strings | select(length > 0)'
)
unset TOKEN

./config.sh --url "$url" --token "$registration_token" \
  --name "$HOSTNAME" --replace --disableupdate --unattended --ephemeral
unset registration_token

exec ./run.sh
