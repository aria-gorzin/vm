-- name: CreateTruck :one
INSERT INTO trucks (
  client_id, name, capacity
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetTruck :one
SELECT * FROM trucks
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetTruckByClientIdAndName :one
SELECT * FROM trucks
WHERE client_id = $1 AND name = $2 AND deleted_at IS NULL LIMIT 1;

-- name: ListTrucks :many
SELECT * FROM trucks
WHERE deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateTruck :one
UPDATE trucks
SET 
    name = $2,
    capacity = $3,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteTruck :one
UPDATE trucks
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
