-- name: CreateExternalContractUsage :one
INSERT INTO external_contract_usage (
  contract_code, transaction_id, redeemed, error
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetTransactionExternalContractUsage :many
SELECT * FROM external_contract_usage
WHERE transaction_id = $1;

-- name: GetExternalContractUsageForUpdate :one
SELECT * FROM external_contract_usage
WHERE contract_code = $1 AND transaction_id = $2
LIMIT 1
FOR NO KEY UPDATE;

-- name: UpdateExternalContractUsage :one
UPDATE external_contract_usage
SET
  redeemed = $2,
  error = $3
WHERE id = $1
RETURNING *;

-- name: ListExternalContractUsages :many
SELECT ecu.*, t.machine_id FROM external_contract_usage ecu
JOIN transactions t ON ecu.transaction_id = t.id
WHERE (sqlc.narg(machine_id)::bigint IS NULL OR t.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(contract_code)::varchar IS NULL OR ecu.contract_code = sqlc.narg(contract_code))
ORDER BY ecu.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
