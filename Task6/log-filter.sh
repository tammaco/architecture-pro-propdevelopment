#!/bin/bash

INPUT="${1:-audit.log}"
OUTPUT="${2:-audit-extract.json}"

echo "Фильтрация $INPUT -> $OUTPUT"

jq -c 'select(
 
  (.objectRef.resource? == "rolebindings" and (.verb? == "create" or .verb? == "update" or .verb? == "patch")) or
  
  (.objectRef.resource? == "secrets" and (.verb? == "get" or .verb? == "list" or .verb? == "watch")) or

  (.objectRef.subresource? == "exec") or
  
  (.objectRef.resource? == "pods" and .verb? == "create" and (.requestObject.spec.containers[0]?.securityContext?.privileged? == true)) or
    
  (.objectRef.resource? == "serviceaccounts" and .verb? == "create") or
  
  (.responseStatus?.code? == 403) or
  
  ((.requestURI? // "" | ascii_downcase) | test("audit-policy"))
)' "$INPUT" | jq -s '.' > "$OUTPUT"

COUNT=$(jq length "$OUTPUT")
echo "Найдено подозрительных событий: $COUNT"