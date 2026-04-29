# Создание namespace

```
kubectl create namespace app-test
```

# Создание сервисов

```
kubectl -n app-test run front-end-app --image=nginx --port 80 --expose --labels role=front-end
kubectl -n app-test run back-end-api-app --image=nginx --port 80 --expose --labels role=back-end-api
kubectl -n app-test run admin-front-end-app --image=nginx --port 80 --expose --labels role=admin-front-end
kubectl -n app-test run admin-back-end-api-app --image=nginx --port 80 --expose --labels role=admin-back-end-api
```

# Разграничение трафика между сервисами API и сервисами, которые используют их UI 

## non-admin

```
kubectl apply -f non-admin-api-allow.yaml
```

## admin

```
kubectl apply -f admin-api-allow.yaml
```