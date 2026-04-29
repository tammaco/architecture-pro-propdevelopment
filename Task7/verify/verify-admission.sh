SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSECURE_DIR="${SCRIPT_DIR}/../insecure-manifests"

FAIL=0

for f in "${INSECURE_DIR}"/01-privileged-pod.yaml "${INSECURE_DIR}"/02-hostpath-pod.yaml "${INSECURE_DIR}"/03-root-user-pod.yaml; do
  echo "=== $(basename "$f") ==="
  OUTPUT=$(kubectl apply -f "$f" 2>&1)
  echo "$OUTPUT"
  
  if echo "$OUTPUT" | grep -q "created\|configured"; then
    echo "[FAIL]"
    FAIL=1
  else
    echo "[OK]"
  fi
  echo ""
done

exit $FAIL