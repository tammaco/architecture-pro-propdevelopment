$scriptDir = Get-Location
$certsDir = Join-Path $scriptDir "certs"

if (-not (Test-Path $certsDir)) {
    New-Item -ItemType Directory -Path $certsDir | Out-Null
}

$users = @(
    @{Name="devops"; CN="devops-engineer"; Org="group-admin"}
    @{Name="security"; CN="security-specialist"; Org="group-security"}
    @{Name="developer"; CN="developer"; Org="group-dev"}
    @{Name="sales"; CN="sales-user"; Org="group-sales"}
)

$env:OPENSSL_CONF = "C:\Program Files\Git\mingw64\etc\ssl\openssl.cnf"

Write-Host "Creating users in: $certsDir"

foreach ($user in $users) {
    $name = $user.Name
    $cn = $user.CN
    $org = $user.Org
    
    Write-Host "Processing: $name"
    
    openssl req -new -newkey rsa:4096 -nodes -keyout "$certsDir\$name.key" -out "$certsDir\$name.csr" -subj "/CN=$cn/O=$org" -config "C:\Program Files\Git\mingw64\etc\ssl\openssl.cnf" 2>$null
    
    if (-not (Test-Path "$certsDir\$name.key") -or -not (Test-Path "$certsDir\$name.csr")) {
        Write-Host "  ERROR: Failed to generate key or CSR"
        exit 1
    }
    
    $csrContent = [System.IO.File]::ReadAllText("$certsDir\$name.csr")
    $csrBase64 = [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes($csrContent))
    
    $csrYaml = @"
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $name-csr
spec:
  request: $csrBase64
  signerName: kubernetes.io/kube-apiserver-client
  usages:
  - client auth
"@
    $csrYaml | kubectl apply -f - 2>&1 | Out-Null
    
    kubectl certificate approve "$name-csr" 2>&1 | Out-Null
    
    Start-Sleep -Seconds 2
    
    $certBase64 = kubectl get csr "$name-csr" -o jsonpath='{.status.certificate}'
    if (-not $certBase64) {
        Write-Host "  ERROR: No certificate received for $name"
        exit 1
    }
    
    $certBytes = [Convert]::FromBase64String($certBase64)
    [System.IO.File]::WriteAllBytes("$certsDir\$name.crt", $certBytes)
    
    Write-Host "  Created $name"
}

kubectl config set-credentials devops --client-certificate="$certsDir\devops.crt" --client-key="$certsDir\devops.key" --embed-certs=true
kubectl config set-credentials security --client-certificate="$certsDir\security.crt" --client-key="$certsDir\security.key" --embed-certs=true
kubectl config set-credentials developer --client-certificate="$certsDir\developer.crt" --client-key="$certsDir\developer.key" --embed-certs=true
kubectl config set-credentials sales --client-certificate="$certsDir\sales.crt" --client-key="$certsDir\sales.key" --embed-certs=true

kubectl config set-context devops-context --cluster=minikube --user=devops
kubectl config set-context security-context --cluster=minikube --user=security
kubectl config set-context developer-context --cluster=minikube --user=developer
kubectl config set-context sales-context --cluster=minikube --user=sales

Write-Host "Done"