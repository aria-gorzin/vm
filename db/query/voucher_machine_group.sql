-- name: CreateVoucherMachineGroup :one
INSERT INTO voucher_machine_groups (
  voucher_id, machine_group_id, count
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: CreateManyVoucherMachineGroups :copyfrom
INSERT INTO voucher_machine_groups (
  voucher_id, machine_group_id, count
) VALUES (
  $1, $2, $3
);

-- name: GetVoucherMachineGroup :one
SELECT * FROM voucher_machine_groups
WHERE id = $1 LIMIT 1;

-- name: GetVoucherMachineGroupByVoucherIdAndMachineGroupId :one
SELECT * FROM voucher_machine_groups
WHERE voucher_id = $1 AND machine_group_id = $2 LIMIT 1;

-- name: ListVoucherMachineGroups :many
SELECT * FROM voucher_machine_groups
WHERE (sqlc.narg(voucher_id)::bigint IS NULL OR voucher_id = sqlc.narg(voucher_id))
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR machine_group_id = sqlc.narg(machine_group_id))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateVoucherMachineGroup :one
UPDATE voucher_machine_groups
SET
  count = $2,
  updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteVoucherMachineGroup :exec
DELETE FROM voucher_machine_groups
WHERE id = $1;
