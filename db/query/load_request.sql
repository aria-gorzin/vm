-- name: CreateLoadRequest :one
INSERT INTO load_requests (
  created_by_id, assigned_to_id, truck_id, notes, travel_document, status
) VALUES (
  $1, $2, $3, $4, $5, $6
) RETURNING *;

-- name: GetLoadRequest :one
SELECT * FROM load_requests
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetLoadRequestForUpdate :one
SELECT * FROM load_requests
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetLoadRequestDetails :one
SELECT lr.*,
       u1.name AS created_by_name,
       u2.name AS assigned_to_name,
        t.name AS truck_name
FROM load_requests lr
LEFT JOIN users u1 ON lr.created_by_id = u1.id
LEFT JOIN users u2 ON lr.assigned_to_id = u2.id
LEFT JOIN trucks t ON lr.truck_id = t.id
WHERE lr.id = $1 AND lr.deleted_at IS NULL LIMIT 1;

-- name: ListLoadRequests :many
SELECT
  lr.*,
  u1.name AS created_by_name,
  u2.name AS assigned_to_name,
  t.name AS truck_name
FROM load_requests lr
LEFT JOIN users u1 ON lr.created_by_id = u1.id
LEFT JOIN users u2 ON lr.assigned_to_id = u2.id
LEFT JOIN trucks t ON lr.truck_id = t.id
WHERE lr.deleted_at IS NULL
  AND (sqlc.narg(status)::load_request_status_enum IS NULL OR lr.status = sqlc.narg(status))
  AND (sqlc.narg(created_by_id)::bigint IS NULL OR lr.created_by_id = sqlc.narg(created_by_id))
  AND (sqlc.narg(assigned_to_id)::bigint IS NULL OR lr.assigned_to_id = sqlc.narg(assigned_to_id))
  AND (sqlc.narg(truck_id)::bigint IS NULL OR lr.truck_id = sqlc.narg(truck_id))
ORDER BY lr.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateLoadRequest :one
UPDATE load_requests
SET 
    assigned_to_id = $2,
    truck_id = $3,
    notes = $4,
    travel_document = $5,
    status = $6,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteLoadRequest :one
UPDATE load_requests
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
