-- name: CreateChamber :one
INSERT INTO chambers (
  layout_items_id, machine_id, cylinder_id, status, enabled
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetChamber :one
SELECT * FROM chambers
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetChamberDetails :one
SELECT 
  c.*,
  ct.name AS chamber_type,
  li.position AS position,
  li.number AS number,
  li.door AS door,
  li.camera AS camera,
  li.carousel AS carousel
FROM chambers c
JOIN layout_items li ON c.layout_items_id = li.id
JOIN chamber_types ct ON li.type_id = ct.id
WHERE c.id = $1 AND c.deleted_at IS NULL
LIMIT 1;

-- name: GetChamberForUpdate :one
SELECT * FROM chambers
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetMachineChambers :many
SELECT 
  c.*,
  ct.name AS chamber_type,
  li.position AS position,
  li.number AS number,
  li.door AS door,
  li.camera AS camera,
  li.carousel AS carousel
FROM chambers c
JOIN layout_items li ON c.layout_items_id = li.id
JOIN chamber_types ct ON li.type_id = ct.id
WHERE c.machine_id = $1 AND c.deleted_at IS NULL;

-- name: UpdateChamber :one
UPDATE chambers
SET
  cylinder_id = $2,
  status = $3,
  enabled = $4,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteChamber :one
UPDATE chambers
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
