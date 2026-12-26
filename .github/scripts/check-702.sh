#!/usr/bin/env bash
# The 7.02 gate. Downports a scratch copy of src/ in build/702 and checks it
# with the v702 syntax - src/ itself is never rewritten.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
build="$root/build/702"

# constants 7.02 does not have, which abaplint cannot see: its 7.02 check
# runs against the cl_abap_typedescr of open-abap-core, which has them all
# (the vendored ajson and S-RTTI in src/00/01 and src/00/02 are left out)
if grep -rniF --include='*.abap' '=>typekind_int8' "$root/src" | grep -v -e "^$root/src/00/01/" -e "^$root/src/00/02/"; then
  echo "check-702: typekind_int8 does not exist before 7.50 - write \`8\` (z2ui5_cl_utk_util_context)" >&2
  exit 1
fi

rm -rf "$build"
mkdir -p "$build"
cp -r "$root/src" "$build/src"
cp "$root/.github/abaplint/abap_702.jsonc" "$build/abaplint.jsonc"

cd "$build"
# --fix exits non-zero while findings remain; the check below decides
npx abaplint --fix abaplint.jsonc > /dev/null 2>&1 || true
npx abaplint abaplint.jsonc
