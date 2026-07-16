-- name: CreateCylinder :one
INSERT INTO cylinders (
  gas_type, name, detection_str, illegal_above_row, image, client_id, capacity, display_capacity, contract_required
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9
) RETURNING *;

-- name: GetCylinder :one
SELECT * FROM cylinders
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetCylinderDetails :one
SELECT
  c.*,
  cl.name AS client_name,
  json_agg(
    json_build_object(
      'language', cn.language,
      'name', cn.name
    )
  ) AS names
FROM cylinders c
JOIN clients cl ON c.client_id = cl.id
JOIN cylinder_names cn ON c.id = cn.cylinder_id
WHERE c.id = $1 AND c.deleted_at IS NULL
GROUP BY c.id
LIMIT 1;

-- name: GetCylinderForUpdate :one
SELECT * FROM cylinders
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetCylinderByClientId :many
SELECT * FROM cylinders
WHERE client_id = $1 AND deleted_at IS NULL;

-- name: ListCylinders :many
SELECT c.*, cl.name AS client_name FROM cylinders c
JOIN clients cl ON c.client_id = cl.id
WHERE c.deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR c.client_id = sqlc.narg(client_id))
  AND (sqlc.narg(gas_type)::gas_type_enum IS NULL OR c.gas_type = sqlc.narg(gas_type))
  AND (sqlc.narg(contract_required)::bool IS NULL OR c.contract_required = sqlc.narg(contract_required))
  AND (sqlc.narg(search)::text IS NULL OR c.name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY c.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: GetMachineCylinders :many
SELECT
  c.*,
  cl.name AS client_name,
  json_agg(
    json_build_object(
      'language', cn.language,
      'name', cn.name
    )
  ) AS names
FROM cylinders c
JOIN clients cl ON c.client_id = cl.id
JOIN cylinder_names cn ON c.id = cn.cylinder_id
JOIN machine_cylinders mc ON c.id = mc.cylinder_id AND mc.deleted_at IS NULL
JOIN machines m ON mc.machine_group_id = m.group_id
JOIN prices p ON p.machine_group_id = m.group_id AND (p.in_cylinder_id = c.id OR p.out_cylinder_id = c.id)
WHERE
  m.id = $1 AND c.deleted_at IS NULL
  AND p.enabled = true AND p.deleted_at IS NULL
GROUP BY c.id, cl.name
ORDER BY c.id;


-- name: UpdateCylinder :one
UPDATE cylinders
SET gas_type = $2,
  name = $3,
  detection_str = $4,
  illegal_above_row = $5,
  client_id = $6,
  capacity = $7,
  display_capacity = $8,
  contract_required = $9,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: UpdateCylinderImage :one
UPDATE cylinders
SET image = $2,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteCylinder :one
UPDATE cylinders
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
