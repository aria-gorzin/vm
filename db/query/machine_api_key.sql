-- name: CreateMachineApiKey :one
INSERT INTO machine_api_keys (
  machine_id,
  api_key_prefix,
  api_key_hash
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetMachineApiKey :one
SELECT * FROM machine_api_keys
WHERE machine_id = $1 LIMIT 1;

-- name: GetMachineApiKeyByPrefix :one
SELECT * FROM machine_api_keys
WHERE api_key_prefix = $1 LIMIT 1;

-- name: UpdateMachineApiKey :one
UPDATE machine_api_keys
SET
  api_key_prefix = $2,
  api_key_hash = $3,
  updated_at = now()
WHERE
  machine_id = $1
RETURNING *;
