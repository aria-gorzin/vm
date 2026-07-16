-- name: CreateCylinderChamberType :one
INSERT INTO cylinder_chamber_types (
  type_id, cylinder_id
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetCylinderChamberTypes :many
SELECT 
  cct.*,
  c.name AS cylinder_name,
  ct.name AS chamber_type_name 
FROM cylinder_chamber_types cct
JOIN cylinders c ON cct.cylinder_id = c.id
JOIN chamber_types ct ON cct.type_id = ct.id
WHERE cct.cylinder_id = $1
ORDER BY cct.id;

-- name: DeleteCylinderChamberType :exec
DELETE FROM cylinder_chamber_types
WHERE id = $1;
