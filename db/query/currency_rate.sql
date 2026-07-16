-- name: CreateCurrencyRate :one
INSERT INTO currency_rates (
  currency, rate
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetCurrencyRate :one
SELECT * FROM currency_rates
WHERE currency = $1 LIMIT 1;

-- name: CreateOrUpdateCurrencyRate :one
INSERT INTO currency_rates (
  currency, rate
) VALUES (
  $1, $2
) ON CONFLICT (currency) DO UPDATE SET rate = EXCLUDED.rate, updated_at = now()
RETURNING *;

-- name: ListCurrencyRates :many
SELECT * FROM currency_rates
ORDER BY currency
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateCurrencyRate :one
UPDATE currency_rates
SET rate = $2,
  updated_at = now()
WHERE currency = $1
RETURNING *;

-- name: DeleteCurrencyRate :exec
DELETE FROM currency_rates
WHERE currency = $1;
