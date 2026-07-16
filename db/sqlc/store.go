package db

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Store defines all functions to execute db queries and transactions
type Store interface {
	Querier
	CreateUserTx(ctx context.Context, arg CreateUserTxParams) (CreateUserTxResult, error)

	TransactionCreateTx(ctx context.Context, arg CreateTransactionTxParams) (CreateTransactionTxResult, error)
	TransactionSelectTypeTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionAgreeInserttionRulesTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionAgreeContractTermsTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionAgreeReceiptlessTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionAgreePrivacyPolicyTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionOpenEmptyChamberTx(ctx context.Context, arg OpenEmptyChamberTxParams) (OpenEmptyChamberTxResult, error)
	TransactionDetectInsertedCylinderTx(ctx context.Context, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error)
	TransactionAgreeDetectionResultsTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionValidateCylinderTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionSelectInsertedCylinderTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionSelectInsertedCylinderDamagesTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionGetListOfPurchaseableCylindersTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionSelectPurchaseCylinderTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionAgreeTransactionPriceSummaryTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionSelectPaymentMethodTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionStartPaymentTx(ctx context.Context, arg StartPaymentTxParams) (StartPaymentTxResult, error)
	TransactionCancelPaymentTx(ctx context.Context, arg EditPaymentTxParams) (EditPaymentTxResult, error)
	TransactionCompletePaymentTx(ctx context.Context, arg EditPaymentTxParams) (EditPaymentTxResult, error)
	TransactionDeliveryTx(ctx context.Context, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error)
	TransactionCloseDoorTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionReturnCylinderTx(ctx context.Context, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error)
	TransactionCreateContractTx(ctx context.Context, arg CreateContractTxParams) (CreateContractTxResult, error)
	TransactionUseVoucherTx(ctx context.Context, arg UseVoucherTxParams) (UseVoucherTxResult, error)
	TransactionRedeemVoucherTx(ctx context.Context, arg RedeemVoucherTxParams) (RedeemVoucherTxResult, error)
	TransactionUseCreditTx(ctx context.Context, arg UseCreditTxParams) (UseCreditTxResult, error)
	TransactionRedeemCreditTx(ctx context.Context, arg RedeemCreditTxParams) (RedeemCreditTxResult, error)
	TransactionRedeemContractTx(ctx context.Context, arg RedeemContractTxParams) (RedeemContractTxResult, error)
	TransactionSetScoreTx(ctx context.Context, arg SetScoreTxParams) (SetScoreTxResult, error)
	TransactionCancelTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionTimeoutTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionRetryTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionEmailReceiptTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionSmsReceiptTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
	TransactionPrintReceiptTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error)
}

// SQLStore provides all functions to execute SQL queries and transactions
type SQLStore struct {
	connPool *pgxpool.Pool
	*Queries
}

// NewStore creates a new store
func NewStore(connPool *pgxpool.Pool) Store {
	return &SQLStore{
		connPool: connPool,
		Queries:  New(connPool),
	}
}
