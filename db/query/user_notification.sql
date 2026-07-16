-- name: CreateUserNotification :one
INSERT INTO user_notifications (
  notification_type, user_id, email, sms, push
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: CreateOrUpdateUserNotification :one
INSERT INTO user_notifications (notification_type, user_id, email, sms, push) VALUES ($1,$2,$3,$4,$5) ON CONFLICT (notification_type, user_id) DO UPDATE SET email = EXCLUDED.email, sms = EXCLUDED.sms, push = EXCLUDED.push, updated_at = now() RETURNING *;

-- name: GetUserNotification :one
SELECT * FROM user_notifications
WHERE id = $1 LIMIT 1;

-- name: GetUserNotificationByNotificationTypeAndUserId :one
SELECT * FROM user_notifications
WHERE notification_type = $1 AND user_id = $2 LIMIT 1;

-- name: ListUserNotifications :many
SELECT * FROM user_notifications
WHERE
  (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(notification_type)::notification_type_enum IS NULL OR notification_type = sqlc.narg(notification_type))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: DeleteUserNotification :exec
DELETE FROM user_notifications
WHERE id = $1;
