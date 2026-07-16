-- name: CreateNotification :one
INSERT INTO notifications (
  client_id, machine_id, notification_type, title, level, content, metadata
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: GetNotification :one
SELECT * FROM notifications
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: ListNotifications :many
SELECT 
  n.*,
  c.name AS client_name,
  m.name AS machine_name
FROM notifications n
LEFT JOIN clients c ON n.client_id = c.id
LEFT JOIN machines m ON n.machine_id = m.id
WHERE n.deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR n.client_id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR n.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(notification_type)::notification_type_enum IS NULL OR n.notification_type = sqlc.narg(notification_type))
  AND (sqlc.narg(level)::notification_level_enum IS NULL OR n.level = sqlc.narg(level))
  AND (sqlc.narg(unread_only)::bool IS NOT TRUE OR n.read_at IS NULL)
ORDER BY n.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: MarkNotificationRead :one
UPDATE notifications 
SET read_at = now() 
WHERE id = $1 AND deleted_at IS NULL RETURNING *;

-- name: SoftDeleteNotification :one
UPDATE notifications
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
