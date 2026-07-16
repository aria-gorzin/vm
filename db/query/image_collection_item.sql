-- name: CreateImageCollectionItem :one
INSERT INTO image_collection_items (
  collection_id, status, image_url
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetImageCollectionItems :many
SELECT * FROM image_collection_items
WHERE collection_id = $1
ORDER BY id;

-- name: UpdateImageCollectionItem :one
UPDATE image_collection_items
SET status = $2,
    error = $3,
    image_url = $4
WHERE id = $1
RETURNING *;

-- name: DeleteImageCollectionItem :exec
DELETE FROM image_collection_items
WHERE id = $1;
