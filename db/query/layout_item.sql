-- name: CreateLayoutItem :one
INSERT INTO layout_items (
  layout_id, type_id, position
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetLayoutItem :one
SELECT * FROM layout_items
WHERE id = $1 LIMIT 1;

-- name: ListLayoutItems :many
SELECT
  li.*,
  ct.name AS type_name
FROM layout_items li
JOIN chamber_types ct ON li.type_id = ct.id
WHERE li.layout_id = $1
ORDER BY li.id;

-- name: UpdateLayoutItem :one
UPDATE layout_items
SET
  type_id = $2,
  position = $3
WHERE id = $1
RETURNING *;

-- name: DeleteLayoutItem :exec
DELETE FROM layout_items
WHERE id = $1;
