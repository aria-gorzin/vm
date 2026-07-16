-- name: CreateLoadRequestCylinder :one
INSERT INTO load_request_cylinders (
  load_request_id, cylinder_id, machine_id, count
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetLoadRequestCylinders :many
SELECT * FROM load_request_cylinders
WHERE load_request_id = $1;

-- name: GetLoadRequestCylinderDetails :one
SELECT lrc.*, c.name AS cylinder_name, m.name AS machine_name FROM load_request_cylinders lrc
LEFT JOIN cylinders c ON lrc.cylinder_id = c.id
LEFT JOIN machines m ON lrc.machine_id = m.id
WHERE lrc.id = $1;

-- name: ListLoadRequestCylinders :many
SELECT lrc.*, c.name AS cylinder_name, m.name AS machine_name FROM load_request_cylinders lrc
LEFT JOIN cylinders c ON lrc.cylinder_id = c.id
LEFT JOIN machines m ON lrc.machine_id = m.id
WHERE (sqlc.narg(load_request_id)::bigint IS NULL OR load_request_id = sqlc.narg(load_request_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cylinder_id = sqlc.narg(cylinder_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
ORDER BY lrc.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateLoadRequestCylinder :one
UPDATE load_request_cylinders
SET 
    count = $2,
    updated_at = now()
WHERE id = $1
RETURNING *;
