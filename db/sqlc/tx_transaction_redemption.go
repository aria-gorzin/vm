package db

import "context"

// CreateContractTxParams records the create_contract action and creates the
// external_contract_usage row it initiates.
type CreateContractTxParams struct {
	TransactionActionTxParams
	Contract CreateExternalContractUsageParams
}

// CreateContractTxResult is the outcome of TransactionCreateContractTx.
type CreateContractTxResult struct {
	TransactionActionTxResult
	Contract ExternalContractUsage
}

func (store *SQLStore) TransactionCreateContractTx(ctx context.Context, arg CreateContractTxParams) (CreateContractTxResult, error) {
	var result CreateContractTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumCreateContract,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.Contract, err = q.CreateExternalContractUsage(ctx, arg.Contract)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumCreateContract), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// RedeemContractTxParams records the redeem_contract action and updates the
// external_contract_usage row it redeems.
type RedeemContractTxParams struct {
	TransactionActionTxParams
	Contract UpdateExternalContractUsageParams
}

// RedeemContractTxResult is the outcome of TransactionRedeemContractTx.
type RedeemContractTxResult struct {
	TransactionActionTxResult
	Contract ExternalContractUsage
}

func (store *SQLStore) TransactionRedeemContractTx(ctx context.Context, arg RedeemContractTxParams) (RedeemContractTxResult, error) {
	var result RedeemContractTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumRedeemContract,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.Contract, err = q.UpdateExternalContractUsage(ctx, arg.Contract)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumRedeemContract), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// UseVoucherTxParams records the use_voucher action and creates the
// voucher_usage row it initiates.
type UseVoucherTxParams struct {
	TransactionActionTxParams
	VoucherUsage CreateVoucherUsageParams
}

// UseVoucherTxResult is the outcome of TransactionUseVoucherTx.
type UseVoucherTxResult struct {
	TransactionActionTxResult
	VoucherUsage VoucherUsage
}

func (store *SQLStore) TransactionUseVoucherTx(ctx context.Context, arg UseVoucherTxParams) (UseVoucherTxResult, error) {
	var result UseVoucherTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumUseVoucher,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.VoucherUsage, err = q.CreateVoucherUsage(ctx, arg.VoucherUsage)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumUseVoucher), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// RedeemVoucherTxParams records the redeem_voucher action and updates the
// voucher_usage row it redeems.
type RedeemVoucherTxParams struct {
	TransactionActionTxParams
	VoucherUsage UpdateVoucherUsageParams
}

// RedeemVoucherTxResult is the outcome of TransactionRedeemVoucherTx.
type RedeemVoucherTxResult struct {
	TransactionActionTxResult
	VoucherUsage VoucherUsage
}

func (store *SQLStore) TransactionRedeemVoucherTx(ctx context.Context, arg RedeemVoucherTxParams) (RedeemVoucherTxResult, error) {
	var result RedeemVoucherTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumRedeemVoucher,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.VoucherUsage, err = q.UpdateVoucherUsage(ctx, arg.VoucherUsage)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumRedeemVoucher), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// UseCreditTxParams records the use_credit action and creates the
// credit_usage row it initiates.
type UseCreditTxParams struct {
	TransactionActionTxParams
	CreditUsage CreateCreditUsageParams
}

// UseCreditTxResult is the outcome of TransactionUseCreditTx.
type UseCreditTxResult struct {
	TransactionActionTxResult
	CreditUsage CreditUsage
}

func (store *SQLStore) TransactionUseCreditTx(ctx context.Context, arg UseCreditTxParams) (UseCreditTxResult, error) {
	var result UseCreditTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumUseCredit,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.CreditUsage, err = q.CreateCreditUsage(ctx, arg.CreditUsage)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumUseCredit), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// RedeemCreditTxParams records the redeem_credit action and updates the
// credit_usage row it redeems.
type RedeemCreditTxParams struct {
	TransactionActionTxParams
	CreditUsage UpdateCreditUsageParams
}

// RedeemCreditTxResult is the outcome of TransactionRedeemCreditTx.
type RedeemCreditTxResult struct {
	TransactionActionTxResult
	CreditUsage CreditUsage
}

func (store *SQLStore) TransactionRedeemCreditTx(ctx context.Context, arg RedeemCreditTxParams) (RedeemCreditTxResult, error) {
	var result RedeemCreditTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumRedeemCredit,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.CreditUsage, err = q.UpdateCreditUsage(ctx, arg.CreditUsage)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumRedeemCredit), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}
