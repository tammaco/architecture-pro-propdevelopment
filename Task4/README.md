# Таблица ролей

| Роль  | Права роли | Группы пользователей |
| --- | --- | --- |
| admin | Привилегированные действия на всех подах | group-admin (DevOps-инженер) |
| secrets-viewer | Просмотр секретов | group-security (Специалист по ИБ) |
| developer | Просмотр и настройка кластера | group-dev (Разработчики, инженер по эксплуатации) |
| viewer | Просмотр кластера | group-sales, group-tenant, group-finance, group-data (Группа сервисов для продаж, Группа сервисов ЖКУ, Финансы, Дата) |

# Применение ролей и привязок в Minikube

## 1. Роли
```
kubectl apply -f Task4\roles\admin.yaml
kubectl apply -f Task4\roles\secrets-viewer.yaml
kubectl apply -f Task4\roles\developer.yaml
kubectl apply -f Task4\roles\viewer.yaml
```

## 2. Привязки
```
kubectl apply -f Task4\bindings\admin.yaml
kubectl apply -f Task4\bindings\secrets-viewer.yaml
kubectl apply -f Task4\bindings\developer.yaml
kubectl apply -f Task4\bindings\viewer.yaml
```

# Создание пользователей

```powershell
cd Task4
.\create-users.ps1
```

# Тестирование прав

## Прав недостаточно (no)
```
kubectl --context=sales-context auth can-i delete pods
```

## Прав недостаточно (yes)
```
kubectl --context=developer-context auth can-i create deployments
```

```
kubectl --context=security-context auth can-i get secrets
```