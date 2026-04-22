#!/usr/bin/env bash
# lib.sh — shared helpers for archivist scripts
# Source via: source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

set -euo pipefail

# ── Vault resolution ─────────────────────────────────────────────────────────

STORE_DIR=""

# init_store [args...]
# Reads VAULT_ROOT env var or --vault <path> from args. Sets STORE_DIR.
init_store() {
  local vault="${VAULT_ROOT:-}"
  local arg
  for arg in "$@"; do
    case "$arg" in
      --vault=*) vault="${arg#--vault=}" ;;
      --vault)   : ;;  # next arg consumed by caller before init_store
    esac
  done
  if [[ -z "$vault" ]]; then
    log ERROR "VAULT_ROOT not set; pass --vault <path> or export VAULT_ROOT"
    exit 3
  fi
  STORE_DIR="${vault%/}/store"
  if [[ ! -d "$STORE_DIR" ]]; then
    log ERROR "store/ not found under $vault"
    exit 3
  fi
}

# ── Logging ──────────────────────────────────────────────────────────────────

log() {
  local level="$1"; shift
  printf '[%s] %s\n' "$level" "$*" >&2
}

# ── Frontmatter helpers (Python3 inline, no external deps) ───────────────────

# get_frontmatter <file>  → JSON object on stdout
get_frontmatter() {
  python3 - "$1" <<'PYEOF'
import sys, re, json

def parse_fm(text):
    m = re.match(r'^---[ \t]*\n(.*?)\n---[ \t]*\n', text, re.DOTALL)
    if not m: return {}
    return parse_block(m.group(1).splitlines(), 0)[0]

def parse_block(lines, base_indent):
    result = {}
    i = 0
    while i < len(lines):
        line = lines[i]
        if not line.strip(): i += 1; continue
        indent = len(line) - len(line.lstrip())
        if indent < base_indent: break
        s = line.strip()
        if s.startswith('- '):
            # unexpected top-level list; skip
            i += 1; continue
        if ':' in s:
            key, _, rest = s.partition(':')
            key = key.strip()
            rest = rest.strip().strip('"\'')
            if rest == '' or rest in ('|', '>'):
                sub = []
                j = i + 1
                while j < len(lines):
                    if not lines[j].strip(): j += 1; continue
                    si = len(lines[j]) - len(lines[j].lstrip())
                    if si <= indent: break
                    sub.append(lines[j]); j += 1
                if sub and sub[0].strip().startswith('- '):
                    result[key] = [l.strip().lstrip('- ').strip().strip('"\'[]')
                                   for l in sub if l.strip().startswith('-')]
                elif sub and ':' in sub[0]:
                    result[key], _ = parse_block(sub, indent + 2)
                else:
                    result[key] = '\n'.join(l.strip() for l in sub)
                i = j; continue
            else:
                result[key] = rest
        i += 1
    return result, i

with open(sys.argv[1]) as f:
    content = f.read()
print(json.dumps(parse_fm(content)))
PYEOF
}

# get_field <file> <key>  → value string on stdout (empty if absent)
get_field() {
  python3 - "$1" "$2" <<'PYEOF'
import sys, re
with open(sys.argv[1]) as f: content = f.read()
m = re.match(r'^---[ \t]*\n(.*?)\n---[ \t]*\n', content, re.DOTALL)
if not m: sys.exit(0)
for line in m.group(1).splitlines():
    if re.match(rf'^{re.escape(sys.argv[2])}\s*:', line):
        val = line.split(':', 1)[1].strip().strip('"\'')
        if val and val not in ('|', '>'):
            print(val)
        break
PYEOF
}

# extract_body_wikilinks <file>  → one id per line (no [[ ]])
extract_body_wikilinks() {
  python3 - "$1" <<'PYEOF'
import sys, re
with open(sys.argv[1]) as f: content = f.read()
body = re.sub(r'^---[ \t]*\n.*?\n---[ \t]*\n', '', content, flags=re.DOTALL)
seen = set()
for link in re.findall(r'\[\[([^\]|#]+?)(?:[|#][^\]]*)?\]\]', body):
    link = link.strip()
    if link not in seen: seen.add(link); print(link)
PYEOF
}

# extract_upstream_ids <file>  → one id per line from links.upstream
extract_upstream_ids() {
  python3 - "$1" <<'PYEOF'
import sys, re
with open(sys.argv[1]) as f: content = f.read()
m = re.match(r'^---[ \t]*\n(.*?)\n---[ \t]*\n', content, re.DOTALL)
if not m: sys.exit(0)
in_links = in_up = False
for line in m.group(1).splitlines():
    s = line.strip()
    if s == 'links:': in_links = True; continue
    if in_links and s == 'upstream:': in_up = True; continue
    if in_up:
        if s.startswith('- '): print(s[2:].strip().strip('"\'[]')); continue
        if s and not s.startswith(' '): break
PYEOF
}

# extract_downstream_ids <file>  → one id per line from links.downstream
extract_downstream_ids() {
  python3 - "$1" <<'PYEOF'
import sys, re
with open(sys.argv[1]) as f: content = f.read()
m = re.match(r'^---[ \t]*\n(.*?)\n---[ \t]*\n', content, re.DOTALL)
if not m: sys.exit(0)
in_links = in_dn = False
for line in m.group(1).splitlines():
    s = line.strip()
    if s == 'links:': in_links = True; continue
    if in_links and s == 'downstream:': in_dn = True; continue
    if in_dn:
        if s.startswith('- '): print(s[2:].strip().strip('"\'[]')); continue
        if s and not s.startswith(' '): break
PYEOF
}

# find_file_by_id <id>  → full path or empty string
find_file_by_id() {
  grep -rl "^id: ${1}$" "${STORE_DIR}" 2>/dev/null | head -1 || true
}

# days_since <iso-date-string>  → integer
days_since() {
  python3 -c "
from datetime import datetime, timezone
import sys
d = sys.argv[1]
try:
    dt = datetime.fromisoformat(d.replace('Z','+00:00'))
    if dt.tzinfo is None: dt = dt.replace(tzinfo=timezone.utc)
    print(max(0, (datetime.now(timezone.utc) - dt).days))
except Exception: print(0)
" "$1"
}

# add_to_downstream <target_file> <new_id>  — idempotent
add_to_downstream() {
  python3 - "$1" "$2" <<'PYEOF'
import sys, re
file, new_id = sys.argv[1], sys.argv[2]
with open(file) as f: content = f.read()
if new_id in content: sys.exit(0)
link = f'"[[{new_id}]]"'
def insert_after_downstream(text):
    lines = text.splitlines(keepends=True)
    out, i, in_dn = [], 0, False
    while i < len(lines):
        line = lines[i]
        s = line.strip()
        if s == 'downstream:':
            in_dn = True; out.append(line); i += 1; continue
        if in_dn:
            if s.startswith('- '):
                out.append(line); i += 1; continue
            # Insert before leaving the list
            ind = '    '
            out.append(f'{ind}- {link}\n')
            in_dn = False
        out.append(line); i += 1
    if in_dn: out.append(f'    - {link}\n')
    return ''.join(out)
with open(file, 'w') as f: f.write(insert_after_downstream(content))
PYEOF
}

# add_to_upstream <file> <new_id>  — idempotent
add_to_upstream() {
  python3 - "$1" "$2" <<'PYEOF'
import sys, re
file, new_id = sys.argv[1], sys.argv[2]
with open(file) as f: content = f.read()
if new_id in content: sys.exit(0)
link = f'"[[{new_id}]]"'
def insert_after_upstream(text):
    lines = text.splitlines(keepends=True)
    out, i, in_up = [], 0, False
    while i < len(lines):
        line = lines[i]
        s = line.strip()
        if s == 'upstream:':
            in_up = True; out.append(line); i += 1; continue
        if in_up:
            if s.startswith('- '):
                out.append(line); i += 1; continue
            ind = '    '
            out.append(f'{ind}- {link}\n')
            in_up = False
        out.append(line); i += 1
    if in_up: out.append(f'    - {link}\n')
    return ''.join(out)
with open(file, 'w') as f: f.write(insert_after_upstream(content))
PYEOF
}
