SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SECURE_DIR="${SCRIPT_DIR}/../secure-manifests"

FAIL=0

for f in "${SECURE_DIR}"/01-secure.yaml "${SECURE_DIR}"/02-secure.yaml "${SECURE_DIR}"/03-secure.yaml; do
  echo "=== $(basename "$f") ==="
  OUTPUT=$(kubectl apply -f "$f" 2>&1)
  echo "$OUTPUT"
  
  if echo "$OUTPUT" | grep -q "created\|configured"; then
    echo "[OK]"
  else
    echo "[FAIL]"
    FAIL=1
  fi
  echo ""
done

echo "=== kubectl get pods -n audit-zone ==="
kubectl get pods -n audit-zone 2>&1

exit $FAIL