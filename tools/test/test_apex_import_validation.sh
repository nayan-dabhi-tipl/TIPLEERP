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
