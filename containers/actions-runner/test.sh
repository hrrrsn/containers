#!/bin/bash
# Runs inside the disposable CI test container. Never contacts GitHub.
set -euo pipefail
cd /home/podman/actions-runner
export REPO=hrrrsn/example TOKEN=test-pat PATH="$PWD:$PATH"

cat > curl <<'MOCK'
#!/bin/bash
set -eu
[[ $(cat) == 'Authorization: Bearer test-pat' ]]
[[ $* != *test-pat* ]]
[[ ${!#} == https://api.github.com/repos/hrrrsn/example/actions/runners/registration-token ]]
echo "$RESPONSE"
MOCK
cat > config.sh <<'MOCK'
#!/bin/bash
set -eu
[[ ! -v TOKEN ]]
[[ $* == "--url https://github.com/hrrrsn/example --token test-registration "* ]]
[[ $* == *" --ephemeral" ]]
touch configured
MOCK
cat > run.sh <<'MOCK'
#!/bin/bash
set -eu
[[ -f configured && ! -v TOKEN && ! -v registration_token ]]
touch ran
MOCK
chmod +x curl config.sh run.sh

RESPONSE='{"token":"test-registration"}' /usr/local/bin/start-runner
test -f ran
rm configured ran
for response in '{}' '{"token":null}' '{"token":""}'; do
  if RESPONSE="$response" /usr/local/bin/start-runner; then
    echo "Accepted invalid registration response: $response" >&2
    exit 1
  fi
  [[ ! -e configured && ! -e ran ]]
done
