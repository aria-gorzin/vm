package db

import (
	"context"

	"github.com/jackc/pgx/v5/pgtype"
)

// TransactionActionTxParams is the common shape shared by every transaction
// action that only needs to update the transaction row, record the action,
// and optionally log a user-facing machine event.
type TransactionActionTxParams struct {
	UpdateTransaction UpdateTransactionParams // ID must be set to the transaction id
	ActionStatus      TransactionActionStatusEnum
	ActionError       pgtype.Text
	ActionMetadata    []byte
	// UserEvent is optional: only actions that surface a user-facing machine
	// event (e.g. select_type, agree_*) need to set it.
	UserEvent *MachineEventInput
}

// TransactionActionTxResult is the outcome of a TransactionActionTxParams-shaped Tx.
type TransactionActionTxResult struct {
	Transaction Transaction
	Action      TransactionAction
	UserEvent   *MachineEvent
}

// transactionActionTx updates the transaction row, records the transaction
// action, and optionally logs a machine event, all within a single db
// transaction. It's the shared core reused by every simple transaction
// action Tx function below.
func (store *SQLStore) transactionActionTx(ctx context.Context, action TransactionActionEnum, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	var result TransactionActionTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        action,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(action), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

func (store *SQLStore) TransactionSelectTypeTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumSelectType, arg)
}

func (store *SQLStore) TransactionAgreeInserttionRulesTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumAgreeInserttionRules, arg)
}

func (store *SQLStore) TransactionAgreeContractTermsTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumAgreeContractTerms, arg)
}

func (store *SQLStore) TransactionAgreeReceiptlessTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumAgreeReceiptless, arg)
}

func (store *SQLStore) TransactionAgreePrivacyPolicyTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumAgreePrivacyPolicy, arg)
}

func (store *SQLStore) TransactionAgreeDetectionResultsTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumAgreeDetectionResults, arg)
}

func (store *SQLStore) TransactionValidateCylinderTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumValidateCylinder, arg)
}

func (store *SQLStore) TransactionSelectInsertedCylinderTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumSelectInsertedCylinder, arg)
}

func (store *SQLStore) TransactionSelectInsertedCylinderDamagesTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumSelectInsertedCylinderDamages, arg)
}

func (store *SQLStore) TransactionGetListOfPurchaseableCylindersTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumGetListOfPurchaseableCylinders, arg)
}

func (store *SQLStore) TransactionSelectPurchaseCylinderTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumSelectPurchaseCylinder, arg)
}

func (store *SQLStore) TransactionAgreeTransactionPriceSummaryTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumAgreeTransactionPriceSummary, arg)
}

func (store *SQLStore) TransactionSelectPaymentMethodTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumSelectPaymentMethod, arg)
}

func (store *SQLStore) TransactionCloseDoorTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumCloseDoor, arg)
}

func (store *SQLStore) TransactionCancelTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumCancel, arg)
}

func (store *SQLStore) TransactionTimeoutTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumTimeout, arg)
}

func (store *SQLStore) TransactionRetryTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumRetry, arg)
}

func (store *SQLStore) TransactionEmailReceiptTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumEmailReceipt, arg)
}

func (store *SQLStore) TransactionSmsReceiptTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumSmsReceipt, arg)
}

func (store *SQLStore) TransactionPrintReceiptTx(ctx context.Context, arg TransactionActionTxParams) (TransactionActionTxResult, error) {
	return store.transactionActionTx(ctx, TransactionActionEnumPrintReceipt, arg)
}
