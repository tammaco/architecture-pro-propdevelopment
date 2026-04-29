# Создание namespace

```
kubectl create namespace audit-zone
kubectl label namespace audit-zone pod-security.kubernetes.io/enforce=restricted
```

# Тестирование insecure-manifests

01. 
```
kubectl apply -f Task7\insecure-manifests\01-privileged-pod.yaml
```

02. 
```
kubectl apply -f Task7\insecure-manifests\02-hostpath-pod.yaml
```

03. 
```
kubectl apply -f Task7\insecure-manifests\03-root-user-pod.yaml
```

# Исправленные манифесты 

Выложены в папку secure-manifests.

# Настройка OPA Gatekeeper

## Установка

```
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm install gatekeeper/gatekeeper --name-template gatekeeper --namespace gatekeeper-system --create-namespace
```


## Применение constraint-templates

```
kubectl apply -f Task7\gatekeeper\constraint-templates/privileged.yaml
kubectl apply -f Task7\gatekeeper\constraint-templates/hostpath.yaml
kubectl apply -f Task7\gatekeeper\constraint-templates/runasnonroot.yaml
```

## Применение constraints

```
kubectl apply -f Task7\gatekeeper\constraints/privileged.yaml
kubectl apply -f Task7\gatekeeper\constraints/hostpath.yaml
kubectl apply -f Task7\gatekeeper\constraints/runasnonroot.yaml
```

## Запуск проверок

```
cd Task7

& "C:\Program Files\Git\bin\bash.exe" -c "./verify/verify-admission.sh"

& "C:\Program Files\Git\bin\bash.exe" -c "./verify/validate-security.sh"
```