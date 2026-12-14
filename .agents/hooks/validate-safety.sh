#!/usr/bin/env bash
# Antigravity PreToolUse hook: enforces the studio's safety deny-list
# (replaces .agents/settings.json permissions.deny).
# Blocks destructive shell commands, .env reads/writes, and binary Unreal asset edits.

INPUT=$(cat)

deny() {
  local msg
  msg=$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')
  printf '{"decision":"deny","reason":"%s"}\n' "$msg"
  exit 0
}

# Extract tool name and relevant args (supports jq or awk fallback)
if command -v jq >/dev/null 2>&1; then
  TOOL=$(printf '%s' "$INPUT" | jq -r '.toolCall.name // empty' 2>/dev/null)
  CMD=$(printf '%s' "$INPUT" | jq -r '.toolCall.args.CommandLine // empty' 2>/dev/null)
  FPATH=$(printf '%s' "$INPUT" | jq -r '.toolCall.args.Path // empty' 2>/dev/null)
else
  TOOL=$(printf '%s' "$INPUT" | LC_ALL=C grep -oE '"name"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"name"[[:space:]]*:[[:space:]]*"//;s/"$//')
  CMD=$(printf '%s' "$INPUT" | LC_ALL=C grep -oE '"CommandLine"[[:space:]]*:[[:space:]]*"(\\.|[^"\\])*"' | head -1 | sed 's/.*"CommandLine"[[:space:]]*:[[:space:]]*"//;s/"$//')
  FPATH=$(printf '%s' "$INPUT" | LC_ALL=C grep -oE '"Path"[[:space:]]*:[[:space:]]*"(\\.|[^"\\])*"' | head -1 | sed 's/.*"Path"[[:space:]]*:[[:space:]]*"//;s/"$//')
fi

case "$TOOL" in
  read_file|write_file|edit_file)
    NORM_PATH=$(printf '%s' "$FPATH" | sed 's|\\\\|/|g; s|\\|/|g')
    case "$NORM_PATH" in
      */.env|*/.env.*|.env|.env.*)
        deny "Blocked by studio safety policy: reading or modifying .env files is not permitted."
        ;;
    esac
    if [ "$TOOL" = "write_file" ] || [ "$TOOL" = "edit_file" ]; then
      case "$NORM_PATH" in
        *.uasset|*.umap)
          deny "Blocked by studio safety policy: binary Unreal assets (.uasset, .umap) must be edited in the Unreal Editor."
          ;;
      esac
    fi
    ;;
  run_command)
    [ -n "$CMD" ] || { printf '{}\n'; exit 0; }
    # Destructive recursive deletes
    if printf '%s' "$CMD" | grep -qiE '(^|[[:space:];|&])rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive[[:space:]]+--force|--force[[:space:]]+--recursive)'; then
      deny "Blocked by studio safety policy: recursive force delete (rm -rf) is not permitted."
    fi
    if printf '%s' "$CMD" | grep -qiE 'Remove-Item[[:space:]].*(-Recurse|-r\b)'; then
      deny "Blocked by studio safety policy: Remove-Item -Recurse is not permitted."
    fi
    # Destructive git operations
    if printf '%s' "$CMD" | grep -qiE 'git[[:space:]].*push[[:space:]].*(--force|[[:space:]]-[a-zA-Z]*f([[:space:]]|$)|[[:space:]]\+)'; then
      deny "Blocked by studio safety policy: force push (git push --force / -f / +) is not permitted."
    fi
    if printf '%s' "$CMD" | grep -qiE 'git[[:space:]].*reset[[:space:]].*--hard'; then
      deny "Blocked by studio safety policy: git reset --hard is not permitted."
    fi
    if printf '%s' "$CMD" | grep -qiE 'git[[:space:]].*clean[[:space:]].*(--force|-[a-zA-Z]*f)'; then
      deny "Blocked by studio safety policy: git clean -f is not permitted."
    fi
    # Privilege escalation / unsafe permissions
    if printf '%s' "$CMD" | grep -qiE '(^|[[:space:];|&])(sudo[[:space:]]|chmod[[:space:]]+777)'; then
      deny "Blocked by studio safety policy: sudo and chmod 777 are not permitted."
    fi
    # Reading or writing .env via shell
    if printf '%s' "$CMD" | grep -qiE '(Get-Content[[:space:]].*\.env|>[[:space:]]*\.env)'; then
      deny "Blocked by studio safety policy: accessing .env files via shell is not permitted."
    fi
    ;;
esac

printf '{}\n'
exit 0
