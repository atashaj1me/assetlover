#!/usr/bin/env bash
# sync-protocols.sh — copy canonical protocol docs into each skill's references/
#
# Canonical source:    ./protocol/
# Per-skill dependency map:  defined below in SKILL_REFS.
#
# Idempotent. Run before packaging any skill for upload to Claude.
# Exits non-zero if drift is detected in --check mode.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROTOCOL_DIR="$REPO_ROOT/protocol"
SKILLS_DIR="$REPO_ROOT/skills"

# Map: SKILL|protocol-file-1,protocol-file-2,...
# Edit when a skill's reference dependencies change.
SKILL_REFS=(
  "archivist|store-schema.md,ingestion-spec.md,gap-taxonomy.md,archivist-script-contract.md,handoff-format.md,enrichment-loop.md"
  "pm|handoff-format.md,phase-gates.md,gap-taxonomy.md,enrichment-loop.md,critique-rigor.md,argument-protocol.md,tutor-questionnaire.md,ingestion-spec.md,store-schema.md"
  "theorist|store-schema.md,argument-protocol.md,handoff-format.md,gap-taxonomy.md,tutor-questionnaire.md,ingestion-spec.md,enrichment-loop.md"
  "mathematician|store-schema.md,handoff-format.md,gap-taxonomy.md,argument-protocol.md"
  "critic|argument-protocol.md,critique-rigor.md"
  "writer|store-schema.md,handoff-format.md,phase-gates.md"
  "tutor|tutor-questionnaire.md,handoff-format.md,argument-protocol.md,enrichment-loop.md,ingestion-spec.md,phase-gates.md,gap-taxonomy.md,store-schema.md"
)

MODE="${1:-sync}"   # sync | check

drift=0

for entry in "${SKILL_REFS[@]}"; do
  skill="${entry%%|*}"
  files="${entry#*|}"
  IFS=',' read -r -a file_list <<< "$files"

  refs_dir="$SKILLS_DIR/$skill/references"
  mkdir -p "$refs_dir"

  for f in "${file_list[@]}"; do
    src="$PROTOCOL_DIR/$f"
    dst="$refs_dir/$f"

    if [[ ! -f "$src" ]]; then
      echo "WARN: $skill wants $f but $src does not exist (not yet drafted)"
      continue
    fi

    if [[ "$MODE" == "check" ]]; then
      if [[ ! -f "$dst" ]] || ! cmp -s "$src" "$dst"; then
        echo "DRIFT: $skill/references/$f differs from protocol/$f"
        drift=1
      fi
    else
      cp "$src" "$dst"
      echo "synced: protocol/$f -> skills/$skill/references/$f"
    fi
  done
done

if [[ "$MODE" == "check" && "$drift" -ne 0 ]]; then
  exit 1
fi
