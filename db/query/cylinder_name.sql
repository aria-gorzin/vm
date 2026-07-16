-- name: CreateCylinderName :one
INSERT INTO cylinder_names (
  cylinder_id, name, language
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetCylinderName :one
SELECT * FROM cylinder_names
WHERE cylinder_id = $1 AND language = $2 LIMIT 1;

-- name: ListCylinderNames :many
SELECT * FROM cylinder_names
WHERE cylinder_id = $1
ORDER BY language;

-- name: UpdateCylinderName :one
UPDATE cylinder_names
SET name = $3,
  updated_at = now()
WHERE cylinder_id = $1 AND language = $2
RETURNING *;

-- name: DeleteCylinderName :exec
DELETE FROM cylinder_names
WHERE cylinder_id = $1 AND language = $2;
