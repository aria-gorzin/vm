-- name: CreateInventoryEvent :one
INSERT INTO inventory_events (
  chamber_id, load_id, transaction_id, user_id, cylinder_id, event_type, status
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: ListInventoryEvents :many
SELECT * FROM inventory_events
WHERE
  (sqlc.narg(chamber_id)::bigint IS NULL OR chamber_id = sqlc.narg(chamber_id))
  AND (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(load_id)::bigint IS NULL OR load_id = sqlc.narg(load_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cylinder_id = sqlc.narg(cylinder_id))
  AND (sqlc.narg(event_type)::inventory_event_type_enum IS NULL OR event_type = sqlc.narg(event_type))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
