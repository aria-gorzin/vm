-- name: CreateExternalCylinder :one
INSERT INTO external_cylinders (
  cylinder_id, external_id, empty_cylinder_id, gas_id, name, cylinder_name, gas_name
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: GetExternalCylinderByCylinderId :one
SELECT * FROM external_cylinders
WHERE cylinder_id = $1 LIMIT 1;

-- name: GetExternalCylinderByCylinderIdForUpdate :one
SELECT * FROM external_cylinders
WHERE cylinder_id = $1
FOR NO KEY UPDATE;

-- name: UpdateExternalCylinder :one
UPDATE external_cylinders
SET external_id = $2,
  empty_cylinder_id = $3,
  gas_id = $4,
  name = $5,
  cylinder_name = $6,
  gas_name = $7,
  updated_at = now()
WHERE cylinder_id = $1
RETURNING *;

-- name: DeleteExternalCylinder :exec
DELETE FROM external_cylinders
WHERE cylinder_id = $1;
