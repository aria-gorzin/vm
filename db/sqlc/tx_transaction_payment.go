package db

import "context"

// StartPaymentTxParams records the start_payment action and creates the
// payment row it initiates.
type StartPaymentTxParams struct {
	TransactionActionTxParams
	Payment CreatePaymentParams
}

// StartPaymentTxResult is the outcome of TransactionStartPaymentTx.
type StartPaymentTxResult struct {
	TransactionActionTxResult
	Payment Payment
}

func (store *SQLStore) TransactionStartPaymentTx(ctx context.Context, arg StartPaymentTxParams) (StartPaymentTxResult, error) {
	var result StartPaymentTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumStartPayment,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.Payment, err = q.CreatePayment(ctx, arg.Payment)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumStartPayment), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// EditPaymentTxParams is shared by transaction actions that update an
// existing payment row (cancel_payment, complete_payment).
type EditPaymentTxParams struct {
	TransactionActionTxParams
	Payment UpdatePaymentParams
}

// EditPaymentTxResult is the outcome of an EditPaymentTxParams-shaped Tx.
type EditPaymentTxResult struct {
	TransactionActionTxResult
	Payment Payment
}

func (store *SQLStore) editPaymentTx(ctx context.Context, action TransactionActionEnum, arg EditPaymentTxParams) (EditPaymentTxResult, error) {
	var result EditPaymentTxResult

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

		result.Payment, err = q.UpdatePayment(ctx, arg.Payment)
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

func (store *SQLStore) TransactionCancelPaymentTx(ctx context.Context, arg EditPaymentTxParams) (EditPaymentTxResult, error) {
	return store.editPaymentTx(ctx, TransactionActionEnumCancelPayment, arg)
}

func (store *SQLStore) TransactionCompletePaymentTx(ctx context.Context, arg EditPaymentTxParams) (EditPaymentTxResult, error) {
	return store.editPaymentTx(ctx, TransactionActionEnumCompletePayment, arg)
}
