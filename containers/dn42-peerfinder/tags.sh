#!/bin/sh
set -eu

version=$(sed -n 's/^AGENT_VERSION = "\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)"$/\1/p' /usr/local/bin/peerfinder-agent.py)
if [ -z "$version" ]; then
    echo "Could not read AGENT_VERSION from the installed Peer Finder agent" >&2
    exit 1
fi

printf '%s\n' "$version"
