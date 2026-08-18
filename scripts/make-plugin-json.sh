#!/usr/bin/env bash
# Usage: run inside a plugin repo clone:  make-plugin-json.sh <name> <description>
set -euo pipefail
NAME="$1"; DESC="$2"
mkdir -p .claude-plugin
cat > .claude-plugin/plugin.json <<JSON
{
  "name": "$NAME",
  "description": "$DESC",
  "version": "1.0.0",
  "author": { "name": "Jim Christian", "email": "hello@jimchristian.net" }
}
JSON
python3 -m json.tool .claude-plugin/plugin.json > /dev/null && echo "wrote + validated .claude-plugin/plugin.json for $NAME"
