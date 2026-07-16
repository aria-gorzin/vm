-- name: CreateChamberType :one
INSERT INTO chamber_types (
  name
) VALUES (
  $1
) RETURNING *;

-- name: GetChamberType :one
SELECT * FROM chamber_types
WHERE id = $1 LIMIT 1;

-- name: GetChamberTypeByName :one
SELECT * FROM chamber_types
WHERE name = $1 LIMIT 1;

-- name: ListChamberTypes :many
SELECT * FROM chamber_types
ORDER BY id;

-- name: UpdateChamberType :one
UPDATE chamber_types
SET name = $2,
  updated_at = now()
WHERE id = $1
RETURNING *;


-- name: DeleteChamberType :exec
DELETE FROM chamber_types
WHERE id = $1;
