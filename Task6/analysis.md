# Отчёт по результатам анализа Kubernetes Audit Log

## Подозрительные события

1. Доступ к секретам:
   - Кто: system:serviceaccount:secure-ops:monitoring
   - Где: namespace kube-system
   - Почему подозрительно: serviceaccount пытается прочитать секреты системного namespace. 
   В случае успеха контроль над кластером может быть захвачен.

2. Привилегированные поды:
   - Кто: system:admin
   - Комментарий: создан под privileged-pod с параметром privileged: true. Привилегированный под имеет возможность запускать процессы на узле, отключать политики безопасности.

3. Использование kubectl exec в чужом поде:
   - Кто: system:admin
   - Что делал: через команду cat /etc/resolv.conf пытается получить информацию о конфигурации кластера

4. Создание RoleBinding с правами cluster-admin:
   - Кто: system:admin
   - К чему привело: ServiceAccount  получил права cluster-admin - полный контроль над кластером

5. Удаление audit-policy.yaml:
   - Кто: admin 
   - Возможные последствия: если файл удалить, события перестанут логироваться, можно пропустить подозрительные действия и расследования инцидентов

## Вывод

Удалось создать RoleBinding с cluster-admin и удалить audit-policy.yaml.
Создан под с privileged: true без проверок.

## Что сделать

Использовать Pod Security Standards, включить Pod Security Admission, включить Audit Log.