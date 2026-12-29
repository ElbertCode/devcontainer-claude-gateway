#!/bin/sh
set -eu

case "$URL" in
  *[[:space:]\"\\]*) echo "claude-gateway: invalid url '$URL'" >&2; exit 1 ;;
  http://?* | https://?*) ;;
  *) echo "claude-gateway: url must start with http:// or https://, got '$URL'" >&2; exit 1 ;;
esac
if [ -z "$KEYCOMMAND" ]; then
  echo "claude-gateway: keyCommand must not be empty" >&2
  exit 1
fi
key_command=$(printf %s "$KEYCOMMAND" | sed 's/[\\"]/\\&/g')

# A new volume takes over the owner of the directory it is mounted on.
install -d -m 700 -o "$_REMOTE_USER" -g "$(id -g "$_REMOTE_USER")" /var/lib/claude-code

mkdir -p /etc/claude-code
cat > /etc/claude-code/managed-settings.json <<EOF
{
  "apiKeyHelper": "$key_command",
  "env": {
    "ANTHROPIC_BASE_URL": "$URL"
  }
}
EOF
