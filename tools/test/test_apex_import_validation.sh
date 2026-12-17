#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "$0")/../.." && pwd)"
mkdir -p "${repo}/build/apex"
fixture="$(mktemp -d "${repo}/build/apex/apex-import-validation.XXXXXX")"
trap 'rm -rf "$fixture"' EXIT
cat > "${fixture}/application.apx" <<'APX'
app TEST (
)
APX
cat > "${fixture}/fake-sql" <<'SQLCL'
#!/usr/bin/env bash
if [[ "${FAKE_VALIDATION:-failure}" == success ]]; then
   printf '%s\n' "Validation successful"
else
   printf '%s\n' "'validate' at column 5: Expected a subcommand"
fi
SQLCL
chmod +x "${fixture}/fake-sql"

if output="$(FAKE_VALIDATION=failure PTL_SQLCL="${fixture}/fake-sql" \
   bash "${repo}/tools/apex_import.sh" 1190 "$fixture" --validate-only 2>&1)"; then
   echo "FAIL validation without the success marker was accepted"
   exit 1
fi
if ! grep -q "no validation success message found" <<<"$output"; then
   printf '%s\n' "$output"
   echo "FAIL validation failure was not reported clearly"
   exit 1
fi
echo "PASS validation without the success marker is rejected"

FAKE_VALIDATION=success PTL_SQLCL="${fixture}/fake-sql" \
   bash "${repo}/tools/apex_import.sh" 1190 "$fixture" --validate-only >/dev/null
echo "PASS explicit validation success marker is accepted"

# module-v1 STEP 6: the import refuses an id that holds another application (alias guard). The fake SQLcl answers the
# alias query with $FAKE_ALIAS and records any "apex import" command in a marker file; a refused run must never import.
cat > "${fixture}/fake-sql-alias" <<'SQLCL'
#!/usr/bin/env bash
input="$(cat)"
if grep -q "apex import" <<<"$input"; then touch "${FAKE_MARKER}"; printf '%s\n' "Import successful"; exit 0; fi
if grep -q "from apex_applications" <<<"$input"; then printf '%s\n' "${FAKE_ALIAS:-}"; exit 0; fi
printf '%s\n' "Validation successful"
SQLCL
chmod +x "${fixture}/fake-sql-alias"
marker="${fixture}/imported"
id="$(grep -m1 -oE '^[0-9]+' "${repo}/tools/apex_allowed_ids.txt")"   # an allowed id; nothing real is touched (fake SQLcl)
if output="$(FAKE_ALIAS=DCM-IDEA FAKE_MARKER="$marker" PTL_SQLCL="${fixture}/fake-sql-alias" \
   bash "${repo}/tools/apex_import.sh" "$id" "$fixture" 2>&1)" || [ -e "$marker" ]; then
   printf '%s\n' "$output"; echo "FAIL an id holding another application was not refused"; exit 1
fi
grep -q "Nothing imported" <<<"$output" || { printf '%s\n' "$output"; echo "FAIL refusal not reported"; exit 1; }
echo "PASS an id holding another application is refused, nothing imported"
FAKE_ALIAS=TEST FAKE_MARKER="$marker" PTL_SQLCL="${fixture}/fake-sql-alias" bash "${repo}/tools/apex_import.sh" "$id" "$fixture" >/dev/null
[ -e "$marker" ] || { echo "FAIL same alias was not imported"; exit 1; }
rm -f "$marker"
echo "PASS the same alias is imported again"
FAKE_ALIAS= FAKE_MARKER="$marker" PTL_SQLCL="${fixture}/fake-sql-alias" bash "${repo}/tools/apex_import.sh" "$id" "$fixture" >/dev/null
[ -e "$marker" ] || { echo "FAIL a free id was not imported"; exit 1; }
echo "PASS a free id is imported"
