-- name: CreateNotificationUsage :one
INSERT INTO notification_usage (
  client_id, notification_type, transaction_id, user_id, machine_id, channel, delivered, error
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8
) RETURNING *;

-- name: GetNotificationUsage :one
SELECT * FROM notification_usage
WHERE id = $1 LIMIT 1;

-- name: UpdateNotificationUsage :one
UPDATE notification_usage
SET
  delivered = $2,
  error = $3
WHERE id = $1
RETURNING *;

-- name: ListNotificationUsage :many
SELECT
  nu.*,
  c.name AS client_name,
  m.name AS machine_name
FROM notification_usage nu
LEFT JOIN clients c ON nu.client_id = c.id
LEFT JOIN machines m ON nu.machine_id = m.id
WHERE
  (sqlc.narg(client_id)::bigint IS NULL OR nu.client_id = sqlc.narg(client_id))
  AND (sqlc.narg(notification_type)::notification_type_enum IS NULL OR nu.notification_type = sqlc.narg(notification_type))
  AND (sqlc.narg(transaction_id)::bigint IS NULL OR nu.transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR nu.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR nu.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(channel)::notification_channel_enum IS NULL OR nu.channel = sqlc.narg(channel))
ORDER BY nu.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
