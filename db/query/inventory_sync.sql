-- name: CreateInventorySync :one
INSERT INTO inventory_syncs (
  machine_id, user_id, status, error
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetInventorySync :one
SELECT * FROM inventory_syncs
WHERE id = $1 LIMIT 1;

-- name: GetInventorySyncForUpdate :one
SELECT * FROM inventory_syncs
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: GetInventorySyncDetails :one
SELECT 
  syncs.*,
  m.name AS machine_name,
  u.name AS user_name
FROM inventory_syncs syncs
LEFT JOIN machines m ON syncs.machine_id = m.id
LEFT JOIN users u ON syncs.user_id = u.id
WHERE syncs.id = $1 LIMIT 1;

-- name: ListInventorySyncs :many
SELECT 
  syncs.*,
  m.name AS machine_name,
  u.name AS user_name 
FROM inventory_syncs syncs
LEFT JOIN machines m ON syncs.machine_id = m.id
LEFT JOIN users u ON syncs.user_id = u.id
WHERE (sqlc.narg(machine_id)::bigint IS NULL OR syncs.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR syncs.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(status)::sync_status_enum IS NULL OR syncs.status = sqlc.narg(status))
ORDER BY syncs.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateInventorySync :one
UPDATE inventory_syncs
SET status = $2,
    error = $3,
    updated_at = now()
WHERE id = $1
RETURNING *;
