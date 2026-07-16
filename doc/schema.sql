-- SQL dump generated using DBML (dbml.dbdiagram.io)
-- Database: PostgreSQL
-- Generated at: 2026-07-13T09:36:59.079Z

BEGIN;
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE "machine_type_enum" AS ENUM (
  'propane_welding',
  'co2'
);

CREATE TYPE "chamber_status_enum" AS ENUM (
  'empty',
  'unknown',
  'full_cylinder',
  'empty_cylinder',
  'reserved_cylinder',
  'train'
);

CREATE TYPE "gas_type_enum" AS ENUM (
  'welding',
  'butane',
  'propane',
  'co2'
);

CREATE TYPE "inventory_event_type_enum" AS ENUM (
  'loaded',
  'dispensed',
  'returned',
  'detected',
  'corrected',
  'reserved',
  'released'
);

CREATE TYPE "load_request_status_enum" AS ENUM (
  'pending',
  'truck_assigned',
  'truck_dispatched',
  'in_progress',
  'completed',
  'canceled'
);

CREATE TYPE "fix_request_status_enum" AS ENUM (
  'pending',
  'assigned',
  'in_progress',
  'completed',
  'canceled'
);

CREATE TYPE "machine_status_enum" AS ENUM (
  'ready',
  'checking',
  'error'
);

CREATE TYPE "notification_level_enum" AS ENUM (
  'info',
  'warn',
  'error',
  'critical'
);

CREATE TYPE "notification_channel_enum" AS ENUM (
  'email',
  'sms',
  'push'
);

CREATE TYPE "payment_status_enum" AS ENUM (
  'pending',
  'authorized',
  'captured',
  'failed',
  'canceled',
  'refunded',
  'partially_refunded'
);

CREATE TYPE "refund_status_enum" AS ENUM (
  'pending',
  'authorized',
  'success',
  'failed'
);

CREATE TYPE "payment_method_enum" AS ENUM (
  'payment_terminal',
  'vipps',
  'stripe'
);

CREATE TYPE "refund_type_enum" AS ENUM (
  'none',
  'full',
  'partial'
);

CREATE TYPE "refund_limit_type_enum" AS ENUM (
  'none',
  'last_payment',
  'last_successful_payment',
  'past_seconds'
);

CREATE TYPE "two_factor_type_enum" AS ENUM (
  'none',
  'email',
  'sms',
  'totp'
);

CREATE TYPE "user_role_enum" AS ENUM (
  'superuser',
  'owner',
  'admin',
  'maintainer',
  'operator',
  'driver',
  'customer'
);

CREATE TYPE "transaction_type_enum" AS ENUM (
  'purchase',
  'exchange'
);

CREATE TYPE "delivery_status_enum" AS ENUM (
  'pending',
  'delivering',
  'delivered',
  'failed'
);

CREATE TYPE "transaction_source_enum" AS ENUM (
  'mobile',
  'dashboard',
  'machine'
);

CREATE TYPE "transaction_action_enum" AS ENUM (
  'create', -- machine unavailable, machine busy, machine error, machine offline, inventory empty, machine ready
  'select_type', -- purchase, exchange
  'agree_inserttion_rules', -- did not agree, agreed
  'agree_contract_terms', -- did not agree, agreed
  'agree_receiptless', -- did not agree, agreed
  'agree_privacy_policy', -- did not agree, agreed
  'open_empty_chamber', -- move to empty chamber failed, open door failed, door opened
  'detect_inserted_cylinder', -- move to detect position failed, capture image failed, detection failed, detection succeeded with penalties, detection succeeded with no penalties
  'agree_detection_results', -- did not agree abort, did not agree retry, agreed continue
  'validate_cylinder', -- admin validates cylinder
  'select_inserted_cylinder', -- select one of insertable cylinders
  'select_inserted_cylinder_damages', -- select one of damages, select none
  'get_list_of_purchaseable_cylinders', -- get list of purchaseable cylinders
  'select_purchase_cylinder', -- select one of purchaseable cylinders
  'agree_transaction_price_summary', -- did not agree, agreed
  'select_payment_method', -- select one of payment methods
  'start_payment', -- validating transaction status failed, start payment failed, start payment succeeded
  'cancel_payment', -- cancel payment failed, cancel payment succeeded
  'complete_payment', -- payment completed with failure, payment timed out, payment completed with success
  'delivery', -- move to delivery position failed, door open failed, delivery completed
  'close_door', -- customer closed the door, customer did not close the door, door closed automatically
  'return_cylinder', -- move to return position failed, door open failed, return completed
  'create_contract', -- validating contract information failed, create contract failed, create contract succeeded
  'use_voucher', -- validating voucher failed, use voucher failed, use voucher succeeded
  'redeem_voucher', -- redeem voucher failed, redeem voucher succeeded
  'use_credit', -- validating credit failed, use credit failed, use credit succeeded
  'redeem_credit', -- redeem credit failed, redeem credit succeeded
  'redeem_contract', -- redeem contract failed, redeem contract succeeded
  'set_score', -- select from 1 to 5
  'cancel', -- cancel
  'timeout', -- timeout
  'retry', -- retry failed, retry succeeded
  'email_receipt', -- email receipt failed, email receipt succeeded
  'sms_receipt', -- sms receipt failed, sms receipt succeeded
  'print_receipt' -- print receipt failed, print receipt succeeded
);

CREATE TYPE "transaction_action_status_enum" AS ENUM (
  'pending',
  'in_progress',
  'failed',
  'succeeded'
);

CREATE TYPE "price_adjustment_type_enum" AS ENUM (
  'discount',
  'voucher',
  'credit',
  'create_contract',
  'renew_contract',
  'cap_penalty',
  'valve_penalty',
  'label_penalty',
  'manual'
);

CREATE TYPE "machine_event_type_enum" AS ENUM (
  'user_action',
  'server_action',
  'machine_error',
  'machine_offline',
  'server_error'
);

CREATE TYPE "in_cylinder_status_enum" AS ENUM (
  'not_applicable',
  'pending',
  'received',
  'validating',
  'validated',
  'validation_failed',
  'returned'
);

CREATE TYPE "transaction_payment_status_enum" AS ENUM (
  'pending',
  'in_progress',
  'paid',
  'failed',
  'canceled',
  'refunded'
);

CREATE TYPE "transaction_status_enum" AS ENUM (
  'active',
  'committed',
  'aborting',
  'aborted',
  'canceled',
  'timed_out'
);

CREATE TYPE "sync_status_enum" AS ENUM (
  'pending',
  'syncing',
  'synced',
  'failed',
  'canceled'
);

CREATE TYPE "collection_status_enum" AS ENUM (
  'pending',
  'collecting',
  'finished',
  'failed',
  'canceled'
);

CREATE TYPE "sync_request_type_enum" AS ENUM (
  'pull',
  'push'
);

CREATE TYPE "machine_availability_status_enum" AS ENUM (
  'available',
  'error',
  'offline',
  'locked',
  'maintenance'
);

CREATE TYPE "demand_failure_type_enum" AS ENUM (
  'no_quantity',
  'payment_method_unavailable',
  'invalid_inserted_cylinder',
  'move_failed',
  'door_failed'
);

CREATE TYPE "notification_type_enum" AS ENUM (
  'low_inventory',
  'repeated_transaction_failure',
  'machine_error',
  'machine_offline',
  'machine_locked',
  'information'
);

CREATE TYPE "camera_status_enum" AS ENUM (
  'available',
  'broken',
  'disabled'
);

CREATE TYPE "door_status_enum" AS ENUM (
  'enabled',
  'disabled',
  'always_closed',
  'always_open'
);

CREATE TYPE "printer_status_enum" AS ENUM (
  'offline',
  'no_paper',
  'paper_near_end',
  'unknown_error',
  'disconnected',
  'available'
);

CREATE TYPE "carousel_status_enum" AS ENUM (
  'moving',
  'ready',
  'stopping',
  'stopped',
  'preparing',
  'accelerating'
);

CREATE TYPE "transaction_chamber_action_enum" AS ENUM (
  'insert',
  'deliver'
);

CREATE TYPE "user_contract_status_enum" AS ENUM (
  'pending',
  'active',
  'canceled',
  'suspended'
);

CREATE TYPE "config_entity_type_enum" AS ENUM (
  'client',
  'machine_group',
  'machine',
  'external_machine',
  'cylinder',
  'contract',
  'payment_method'
);

CREATE TABLE "clients" (
  "id" bigserial PRIMARY KEY,
  "vr_name" varchar(255) NOT NULL,
  "name" varchar(255),
  "display_name" varchar(255),
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_clients_name" ON "clients" ("name");
CREATE INDEX "ix_clients_vr_name" ON "clients" ("vr_name");

CREATE TABLE "machine_groups" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "name" varchar(255) NOT NULL,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_machine_groups_name" ON "machine_groups" ("name");
CREATE INDEX "ix_machine_groups_client_id" ON "machine_groups" ("client_id");

CREATE TABLE "machines" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "group_id" bigint REFERENCES machine_groups(id) ON DELETE SET NULL,
  "layout_id" bigint REFERENCES layouts(id) ON DELETE SET NULL,
  "terminal_id" varchar(255),
  "name" varchar(255) NOT NULL,
  "vr_name" varchar(100) UNIQUE,
  "url" varchar(255) UNIQUE,
  "management_id" varchar(50) UNIQUE,
  "machine_type" machine_type_enum NOT NULL,
  "secret_encrypted" text,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_machines_name" ON "machines" ("name");
CREATE INDEX "ix_machines_client_id" ON "machines" ("client_id");
CREATE INDEX "ix_machines_group_id" ON "machines" ("group_id");
CREATE INDEX "ix_machines_layout_id" ON "machines" ("layout_id");

CREATE TABLE "machine_api_keys" (
  "machine_id" bigint PRIMARY KEY REFERENCES machines(id) ON DELETE CASCADE,
  "api_key_prefix" varchar(16) UNIQUE NOT NULL,
  "api_key_hash" varchar(255) UNIQUE NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_api_keys_machine_id" ON "machine_api_keys" ("machine_id");
CREATE INDEX "ix_machine_api_keys_api_key_prefix" ON "machine_api_keys" ("api_key_prefix");

CREATE TABLE "machine_addresses" (
  "machine_id" bigint PRIMARY KEY REFERENCES machines(id) ON DELETE CASCADE,
  "address" text,
  "region" varchar(255),
  "point" geometry(Point,4326) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_addresses_region" ON "machine_addresses" ("region");
CREATE INDEX "ix_machine_addresses_point" ON "machine_addresses" USING GIST ("point");

CREATE TABLE "machine_camera" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "camera" int,
  "status" camera_status_enum,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_camera_machine_id_created_at" ON "machine_camera" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_camera_current" ON "machine_camera" ("machine_id", "camera") WHERE "current" = true;

CREATE TABLE "machine_door" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "door" int,
  "status" door_status_enum,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_door_machine_id_created_at" ON "machine_door" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_door_current" ON "machine_door" ("machine_id", "door") WHERE "current" = true;

CREATE TABLE "machine_gas_sensor" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "leak" bool,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_gas_sensor_machine_id_created_at" ON "machine_gas_sensor" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_gas_sensor_current" ON "machine_gas_sensor" ("machine_id") WHERE "current" = true;

CREATE TABLE "machine_fan" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "on" bool,
  "temperature" int,
  "current" bool,
  "enabled" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_fan_machine_id_created_at" ON "machine_fan" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_fan_current" ON "machine_fan" ("machine_id") WHERE "current" = true;

CREATE TABLE "machine_printer" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "status" printer_status_enum,
  "temperature" int,
  "current" bool,
  "enabled" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_printer_machine_id_created_at" ON "machine_printer" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_printer_current" ON "machine_printer" ("machine_id") WHERE "current" = true;

CREATE TABLE "machine_payment_terminal" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "transfering" bool,
  "generating_report" bool,
  "error" text,
  "enabled" bool,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_payment_terminal_machine_id_created_at" ON "machine_payment_terminal" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_payment_terminal_current" ON "machine_payment_terminal" ("machine_id") WHERE "current" = true;

CREATE TABLE "machine_carousel" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "number" int,
  "status" carousel_status_enum,
  "front_column" float,
  "goal_column" int,
  "dutycycle" int,
  "direction" int,
  "driver_on" bool,
  "last_movement_error" text,
  "position" int,
  "last_home_time" timestamptz,
  "last_trigger_time" timestamptz,
  "enabled" bool,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_carousel_machine_id_created_at" ON "machine_carousel" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_carousel_current" ON "machine_carousel" ("machine_id", "number") WHERE "current" = true;

CREATE TABLE "machine_locks" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "locked" bool NOT NULL,
  "message" text,
  "reason" text,
  "duration" int,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_locks_machine_id_created_at" ON "machine_locks" ("machine_id", "created_at");
CREATE INDEX "ix_machine_locks_user_id" ON "machine_locks" ("user_id");
CREATE UNIQUE INDEX "ix_machine_locks_current" ON "machine_locks" ("machine_id") WHERE "current" = true;

CREATE TABLE "machine_errors" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "machine_part_id" bigint REFERENCES machine_parts(id) ON DELETE SET NULL,
  "ui_page" varchar(255),
  "ui_snapshot" varchar(255),
  "is_blocker" bool NOT NULL DEFAULT false,
  "duration" int,
  "error" text NOT NULL,
  "note" text,
  "finished_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_errors_machine_id_created_at" ON "machine_errors" ("machine_id", "created_at");
CREATE INDEX "ix_machine_errors_machine_id_machine_part_id_created_at" ON "machine_errors" ("machine_id", "machine_part_id", "created_at");
CREATE INDEX "ix_machine_errors_machine_part_id" ON "machine_errors" ("machine_part_id");
CREATE UNIQUE INDEX "ix_machine_errors_current" ON "machine_errors" ("machine_id") WHERE "finished_at" IS NULL;

CREATE TABLE "machine_onlines" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "online" bool NOT NULL,
  "current" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_onlines_machine_id_created_at" ON "machine_onlines" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_onlines_current" ON "machine_onlines" ("machine_id") WHERE "current" = true;

CREATE TABLE "machine_notes" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "needs_attention" bool NOT NULL DEFAULT false,
  "note" text,
  "is_public" bool NOT NULL DEFAULT false,
  "show" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "removed_at" timestamptz
);
CREATE INDEX "ix_machine_notes_machine_id" ON "machine_notes" ("machine_id");
CREATE INDEX "ix_machine_notes_user_id" ON "machine_notes" ("user_id");

CREATE TABLE "external_machines" (
  "machine_id" bigint PRIMARY KEY REFERENCES machines(id) ON DELETE CASCADE,
  "external_id" varchar(255),
  "terminal_id" varchar(255),
  "name" varchar(255),
  "store_number" varchar(255),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_external_machines_external_id" ON "external_machines" ("external_id");

CREATE TABLE "machine_cylinders" (
  "id" bigserial PRIMARY KEY,
  "cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "machine_group_id" bigint NOT NULL REFERENCES machine_groups(id) ON DELETE CASCADE,
  "min" integer NOT NULL DEFAULT 0,
  "target" integer,
  "sort_order" integer NOT NULL,
  "detection_str" varchar(255),
  "missing_cap_penalty" numeric(12,2) NOT NULL DEFAULT 0,
  "missing_valve_penalty" numeric(12,2) NOT NULL DEFAULT 0,
  "missing_label_penalty" numeric(12,2) NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "machine_cylinders_min_check" CHECK ("min" >= 0),
  CONSTRAINT "machine_cylinders_target_check" CHECK ("target" IS NULL OR "target" >= "min"),
  CONSTRAINT "machine_cylinders_missing_cap_penalty_check" CHECK ("missing_cap_penalty" >= 0),
  CONSTRAINT "machine_cylinders_missing_valve_penalty_check" CHECK ("missing_valve_penalty" >= 0),
  CONSTRAINT "machine_cylinders_missing_label_penalty_check" CHECK ("missing_label_penalty" >= 0)
);
CREATE UNIQUE INDEX "ix_machine_cylinders_cylinder_id_machine_group_id" ON "machine_cylinders" ("cylinder_id", "machine_group_id");
CREATE INDEX "ix_machine_cylinders_machine_group_id" ON "machine_cylinders" ("machine_group_id");

CREATE TABLE "machine_group_updates" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "group_id" bigint NOT NULL REFERENCES machine_groups(id) ON DELETE CASCADE,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_group_updates_machine_id" ON "machine_group_updates" ("machine_id");
CREATE INDEX "ix_machine_group_updates_group_id" ON "machine_group_updates" ("group_id");
CREATE INDEX "ix_machine_group_updates_machine_id_created_at" ON "machine_group_updates" ("machine_id", "created_at");

CREATE TABLE "cylinders" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "gas_type" gas_type_enum,
  "name" varchar(255) NOT NULL,
  "detection_str" varchar(255) NOT NULL,
  "illegal_above_row" integer,
  "image" varchar(255),
  "capacity" numeric(12,3) NOT NULL,
  "display_capacity" varchar(50),
  "contract_required" bool NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "cylinders_illegal_above_row_check" CHECK ("illegal_above_row" IS NULL OR "illegal_above_row" >= 0),
  CONSTRAINT "cylinders_capacity_check" CHECK ("capacity" > 0)
);
CREATE UNIQUE INDEX "ix_cylinders_client_id_name" ON "cylinders" ("client_id", "name");
CREATE INDEX "ix_cylinders_name" ON "cylinders" ("name");

CREATE TABLE "cylinder_names" (
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE CASCADE,
  "name" varchar(255) NOT NULL,
  "language" varchar(50) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  PRIMARY KEY ("cylinder_id", "language")
);

CREATE TABLE "external_cylinders" (
  "cylinder_id" bigint PRIMARY KEY REFERENCES cylinders(id) ON DELETE CASCADE,
  "external_id" varchar(255) NOT NULL,
  "empty_cylinder_id" varchar(255),
  "gas_id" varchar(255),
  "name" varchar(255),
  "cylinder_name" varchar(255),
  "gas_name" varchar(255),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_external_cylinders_external_id" ON "external_cylinders" ("external_id");

CREATE TABLE "chamber_types" (
  "id" bigserial PRIMARY KEY,
  "name" varchar(100) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_chamber_types_name" ON "chamber_types" ("name");

CREATE TABLE "layouts" (
  "id" bigserial PRIMARY KEY,
  "name" varchar(255) NOT NULL,
  "chamber_count" int NOT NULL,
  "carousel_count" int NOT NULL,
  "door_count" int NOT NULL,
  "camera_count" int NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);

CREATE TABLE "layout_items" (
  "id" bigserial PRIMARY KEY,
  "layout_id" bigint NOT NULL REFERENCES layouts(id) ON DELETE CASCADE,
  "type_id" bigint NOT NULL REFERENCES chamber_types(id) ON DELETE CASCADE,
  "position" varchar(255) NOT NULL,
  "number" int NOT NULL,
  "door" int NOT NULL,
  "camera" int NOT NULL,
  "carousel" int NOT NULL
);
CREATE UNIQUE INDEX "ix_layout_items_layout_id_position" ON "layout_items" ("layout_id", "position");
CREATE INDEX "ix_layout_items_type_id" ON "layout_items" ("type_id");

CREATE TABLE "chambers" (
  "id" bigserial PRIMARY KEY,
  "layout_items_id" bigint REFERENCES layout_items(id) ON DELETE CASCADE,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "status" chamber_status_enum NOT NULL DEFAULT 'empty',
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "chambers_is_cylinder_full_check" CHECK (
    (("status" IN ('empty', 'unknown')) AND "cylinder_id" IS NULL) 
    OR (("status" IN ('full_cylinder', 'empty_cylinder', 'reserved_cylinder')) AND "cylinder_id" IS NOT NULL)
  )
);
CREATE UNIQUE INDEX "ix_chambers_machine_id_layout_items_id" ON "chambers" ("machine_id", "layout_items_id");
CREATE INDEX "ix_chambers_cylinder_id" ON "chambers" ("cylinder_id");

CREATE TABLE "cylinder_chamber_types" (
  "id" bigserial PRIMARY KEY,
  "type_id" bigint NOT NULL REFERENCES chamber_types(id) ON DELETE CASCADE,
  "cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_cylinder_chamber_types_type_id_cylinder_id" ON "cylinder_chamber_types" ("type_id", "cylinder_id");
CREATE INDEX "ix_cylinder_chamber_types_cylinder_id" ON "cylinder_chamber_types" ("cylinder_id");

CREATE TABLE "inventory_events" (
  "id" bigserial PRIMARY KEY,
  "chamber_id" bigint NOT NULL REFERENCES chambers(id) ON DELETE CASCADE,
  "load_id" bigint REFERENCES machine_loads(id) ON DELETE SET NULL,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "event_type" inventory_event_type_enum NOT NULL,
  "status" chamber_status_enum NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_inventory_events_chamber_id_created_at" ON "inventory_events" ("chamber_id", "created_at");
CREATE INDEX "ix_inventory_events_load_id" ON "inventory_events" ("load_id");
CREATE INDEX "ix_inventory_events_transaction_id" ON "inventory_events" ("transaction_id");
CREATE INDEX "ix_inventory_events_event_type_created_at" ON "inventory_events" ("event_type", "created_at");
CREATE INDEX "ix_inventory_events_created_at" ON "inventory_events" ("created_at");

CREATE TABLE "machine_events" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "load_id" bigint REFERENCES machine_loads(id) ON DELETE SET NULL,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "type" machine_event_type_enum NOT NULL,
  "action" text NOT NULL,
  "error" text,
  "metadata" jsonb NOT NULL DEFAULT ('{}'),
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_events_machine_id_created_at" ON "machine_events" ("machine_id", "created_at");
CREATE INDEX "ix_machine_events_load_id" ON "machine_events" ("load_id");
CREATE INDEX "ix_machine_events_transaction_id" ON "machine_events" ("transaction_id");
CREATE INDEX "ix_machine_events_user_id" ON "machine_events" ("user_id");
CREATE INDEX "ix_machine_events_type_created_at" ON "machine_events" ("type", "created_at");
CREATE INDEX "ix_machine_events_action" ON "machine_events" ("action");

CREATE TABLE "api_keys" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint REFERENCES clients(id) ON DELETE CASCADE UNIQUE,
  "user_group_id" bigint REFERENCES user_groups(id) ON DELETE CASCADE UNIQUE,
  "key_prefix" varchar(16) UNIQUE NOT NULL,
  "key_hash" varchar(255) UNIQUE NOT NULL,
  "read_only" bool NOT NULL DEFAULT false,
  "last_used_at" timestamptz,
  "deleted_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  CONSTRAINT "api_keys_client_or_user_group_check" CHECK (
    ("client_id" IS NOT NULL AND "user_group_id" IS NULL) OR
    ("client_id" IS NULL AND "user_group_id" IS NOT NULL)
  ),
  UNIQUE ("client_id", "user_group_id")
);
CREATE INDEX "ix_api_keys_key_prefix" ON "api_keys" ("key_prefix");
CREATE INDEX "ix_api_keys_client_id" ON "api_keys" ("client_id");
CREATE INDEX "ix_api_keys_user_group_id" ON "api_keys" ("user_group_id");

CREATE TABLE "counters" (
  "id" bigserial PRIMARY KEY,
  "type" varchar(255) NOT NULL,
  "count" integer NOT NULL DEFAULT 0,

  CONSTRAINT "counters_count_check" CHECK ("count" >= 0)
);

CREATE TABLE "credits" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "original_transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "machine_id" bigint REFERENCES machines(id) ON DELETE SET NULL,
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "creator_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "name" varchar(255),
  "is_valid" bool NOT NULL DEFAULT true,
  "amount" numeric(12,2) NOT NULL,
  "code" varchar(50) NOT NULL,
  "expiry_date" timestamptz,
  "note" varchar(255),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "credits_amount_check" CHECK ("amount" >= 0)
);
CREATE UNIQUE INDEX "ix_credits_client_id_code" ON "credits" ("client_id", "code");
CREATE INDEX "ix_credits_user_id" ON "credits" ("user_id");
CREATE INDEX "ix_credits_machine_id" ON "credits" ("machine_id");
CREATE INDEX "ix_credits_cylinder_id" ON "credits" ("cylinder_id");
CREATE INDEX "ix_credits_creator_id" ON "credits" ("creator_id");
CREATE INDEX "ix_credits_original_transaction_id" ON "credits" ("original_transaction_id");
CREATE INDEX "ix_credits_expiry_date" ON "credits" ("expiry_date");

CREATE TABLE "credit_usage" (
  "id" bigserial PRIMARY KEY,
  "credit_id" bigint NOT NULL REFERENCES credits(id) ON DELETE CASCADE,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "redeemed" bool NOT NULL DEFAULT false,
  "amount" numeric(12,2) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "credit_usage_amount_check" CHECK ("amount" >= 0)
);
CREATE UNIQUE INDEX "ix_credit_usage_credit_id_transaction_id" ON "credit_usage" ("credit_id", "transaction_id");
CREATE INDEX "ix_credit_usage_transaction_id" ON "credit_usage" ("transaction_id");

CREATE TABLE "currency_rates" (
  "currency" varchar(10) PRIMARY KEY,
  "rate" numeric(18,8) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "currency_rates_rate_check" CHECK ("rate" > 0)
);

CREATE TABLE "detection_attempts" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "image" varchar(255),
  "detected_identifier" varchar(255),
  "confidence" numeric(5,4) NOT NULL,
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_detection_attempts_transaction_id" ON "detection_attempts" ("transaction_id");
CREATE INDEX "ix_detection_attempts_cylinder_id" ON "detection_attempts" ("cylinder_id");

CREATE TABLE "machine_loads" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "load_request_id" bigint REFERENCES load_requests(id) ON DELETE SET NULL,
  "completed_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_loads_machine_id_created_at" ON "machine_loads" ("machine_id", "created_at");
CREATE INDEX "ix_machine_loads_user_id" ON "machine_loads" ("user_id");
CREATE INDEX "ix_machine_loads_load_request_id" ON "machine_loads" ("load_request_id");

CREATE TABLE "load_requests" (
  "id" bigserial PRIMARY KEY,
  "created_by_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "assigned_to_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "truck_id" bigint REFERENCES trucks(id) ON DELETE SET NULL,
  "notes" text,
  "travel_document" text,
  "status" load_request_status_enum NOT NULL DEFAULT 'pending',
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_load_requests_status" ON "load_requests" ("status");
CREATE INDEX "ix_load_requests_created_by_id" ON "load_requests" ("created_by_id");
CREATE INDEX "ix_load_requests_assigned_to_id" ON "load_requests" ("assigned_to_id");
CREATE INDEX "ix_load_requests_truck_id" ON "load_requests" ("truck_id");

CREATE TABLE "trucks" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "name" varchar(100) NOT NULL,
  "capacity" integer NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "trucks_capacity_check" CHECK ("capacity" > 0)
);
CREATE UNIQUE INDEX "ix_trucks_client_id_name" ON "trucks" ("client_id", "name");

CREATE TABLE "truck_locations" (
  "id" bigserial PRIMARY KEY,
  "truck_id" bigint NOT NULL REFERENCES trucks(id) ON DELETE CASCADE,
  "point" geometry(Point,4326) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_truck_locations_point" ON "truck_locations" USING GIST ("point");
CREATE INDEX "ix_truck_locations_truck_id_created_at" ON "truck_locations" ("truck_id", "created_at");

CREATE TABLE "load_request_cylinders" (
  "id" bigserial PRIMARY KEY,
  "load_request_id" bigint NOT NULL REFERENCES load_requests(id) ON DELETE CASCADE,
  "cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "count" integer NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "load_request_cylinders_count_check" CHECK ("count" > 0)
);
CREATE UNIQUE INDEX "ix_load_request_cylinders_load_request_id_machine_id_cylinder_id" ON "load_request_cylinders" ("load_request_id", "machine_id", "cylinder_id");
CREATE INDEX "ix_load_request_cylinders_cylinder_id" ON "load_request_cylinders" ("cylinder_id");
CREATE INDEX "ix_load_request_cylinders_machine_id" ON "load_request_cylinders" ("machine_id");

CREATE TABLE "parts" (
  "id" bigserial PRIMARY KEY,
  "name" varchar(100) UNIQUE NOT NULL,
  "description" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);

CREATE TABLE "part_versions" (
  "id" bigserial PRIMARY KEY,
  "part_id" bigint NOT NULL REFERENCES parts(id) ON DELETE CASCADE,
  "version" varchar(50) NOT NULL,
  "description" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_part_versions_part_id_version" ON "part_versions" ("part_id", "version");

CREATE TABLE "machine_parts" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "part_version_id" bigint NOT NULL REFERENCES part_versions(id) ON DELETE CASCADE,
  "part_number" int,
  "note" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "machine_parts_part_number_check" CHECK ("part_number" IS NULL OR "part_number" >= 0)
);
CREATE UNIQUE INDEX "ix_machine_parts_machine_id_part_version_id_part_number" ON "machine_parts" ("machine_id", "part_version_id", "part_number");
CREATE INDEX "ix_machine_parts_part_version_id" ON "machine_parts" ("part_version_id");

CREATE TABLE "machine_checklists" (
  "id" bigserial PRIMARY KEY,
  "name" varchar(255) NOT NULL,
  "type" checklist_type_enum NOT NULL,
  "sort_order" int NOT NULL,
  "layout_id" bigint NOT NULL REFERENCES layouts(id) ON DELETE CASCADE,
  "required" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "checklist_items" (
  "id" bigserial PRIMARY KEY,
  "checklist_id" bigint NOT NULL REFERENCES machine_checklists(id) ON DELETE CASCADE,
  "name" varchar(255) NOT NULL,
  "type" checklist_item_type_enum NOT NULL,
  "description" text NOT NULL,
  "group" varchar(255),
  "required" bool NOT NULL DEFAULT true,
  "sort_order" int NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "part_default_configs" (
  "id" bigserial PRIMARY KEY,
  "part_version_id" bigint NOT NULL REFERENCES part_versions(id) ON DELETE CASCADE,
  "key" varchar(255) NOT NULL,
  "value" text NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "machine_part_config_overrides" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "machine_part_id" bigint NOT NULL REFERENCES machine_parts(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "key" varchar(255) NOT NULL,
  "value" text NOT NULL,
  "current" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_machine_part_config_overrides_machine_id_key" ON "machine_part_config_overrides" ("machine_id", "key") WHERE "current" = true;
CREATE INDEX "ix_machine_part_config_overrides_machine_id" ON "machine_part_config_overrides" ("machine_id");

CREATE TABLE "machine_contexts" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint REFERENCES clients(id) ON DELETE CASCADE,
  "machine_group_id" bigint REFERENCES machine_groups(id) ON DELETE CASCADE,
  "machine_id" bigint REFERENCES machines(id) ON DELETE CASCADE,
  "context" varchar(255),
  "currency" varchar(10) NOT NULL,
  "locale" varchar(20) NOT NULL,
  "lock_message" varchar(255),
  "support_phone_number" varchar(50),
  "support_email" varchar(255),
  "website" varchar(255),
  "receipt_header" varchar(255),
  "receipt_footer" varchar(255),
  "receipt_vat" numeric(5,2),
  "receipt_bottles" bool NOT NULL DEFAULT true,
  "detection_url" varchar(255),
  "max_credit" numeric(12,2),
  "ignore_zero_payments" bool NOT NULL DEFAULT false,
  "default_pin_length" int,
  "delivery_door_count" int,
  "detection_door_count" int,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "machine_contexts_scope_check" CHECK (
    num_nonnulls("client_id", "machine_group_id", "machine_id") = 1
  ),
  CONSTRAINT "machine_contexts_receipt_vat_check" CHECK (
    "receipt_vat" IS NULL OR ("receipt_vat" >= 0 AND "receipt_vat" <= 100)
  ),
  CONSTRAINT "machine_contexts_max_credit_check" CHECK (
    "max_credit" IS NULL OR "max_credit" >= 0
  ),
  CONSTRAINT "machine_contexts_default_pin_length_check" CHECK (
    "default_pin_length" IS NULL OR "default_pin_length" BETWEEN 4 AND 12
  ),
  CONSTRAINT "machine_contexts_delivery_door_count_check" CHECK (
    "delivery_door_count" IS NULL OR "delivery_door_count" >= 0
  ),
  CONSTRAINT "machine_contexts_detection_door_count_check" CHECK (
    "detection_door_count" IS NULL OR "detection_door_count" >= 0
  )
);
CREATE INDEX "ix_machine_contexts_client_id" ON "machine_contexts" ("client_id");
CREATE INDEX "ix_machine_contexts_machine_group_id" ON "machine_contexts" ("machine_group_id");
CREATE INDEX "ix_machine_contexts_machine_id" ON "machine_contexts" ("machine_id");

CREATE TABLE "config_overrides" (
  "id" bigserial PRIMARY KEY,
  "entity_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "entity_type" config_entity_type_enum NOT NULL,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "key" varchar(255) NOT NULL,
  "value" text NOT NULL,
  "encrypted" bool NOT NULL DEFAULT false,
  "current" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_config_overrides_entity_id_key" ON "config_overrides" ("entity_id", "key") WHERE "current" = true;
CREATE INDEX "ix_config_overrides_entity_id" ON "config_overrides" ("entity_id");

CREATE TABLE "fix_requests" (
  "id" bigserial PRIMARY KEY,
  "created_by_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "assigned_to_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "machine_part_id" bigint REFERENCES machine_parts(id) ON DELETE SET NULL,
  "status" fix_request_status_enum NOT NULL DEFAULT 'pending',
  "notes" text,
  "issue" text NOT NULL,
  "action" text,
  "document" varchar(255),
  "resolved_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_fix_requests_machine_id_created_at" ON "fix_requests" ("machine_id", "created_at");
CREATE INDEX "ix_fix_requests_machine_id_machine_part_id_created_at" ON "fix_requests" ("machine_id", "machine_part_id", "created_at");
CREATE INDEX "ix_fix_requests_status" ON "fix_requests" ("status");
CREATE INDEX "ix_fix_requests_created_by_id" ON "fix_requests" ("created_by_id");
CREATE INDEX "ix_fix_requests_assigned_to_id" ON "fix_requests" ("assigned_to_id");
CREATE INDEX "ix_fix_requests_machine_part_id" ON "fix_requests" ("machine_part_id");
CREATE INDEX "ix_fix_requests_machine_id_status" ON "fix_requests" ("machine_id", "status");

CREATE TABLE "machine_maintainers" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "current" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_machine_maintainers_machine_id_created_at" ON "machine_maintainers" ("machine_id", "created_at");
CREATE UNIQUE INDEX "ix_machine_maintainers_current" ON "machine_maintainers" ("machine_id", "user_id") WHERE "current" = true;

CREATE TABLE "machine_status" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "status" machine_status_enum NOT NULL DEFAULT 'ready',
  "error" text,
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "machine_user_groups" (
  "id" bigserial PRIMARY KEY,
  "user_group_id" bigint NOT NULL REFERENCES user_groups(id) ON DELETE CASCADE,
  "machine_group_id" bigint NOT NULL REFERENCES machine_groups(id) ON DELETE CASCADE,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_machine_user_groups_user_group_id_machine_group_id" ON "machine_user_groups" ("user_group_id", "machine_group_id");
CREATE INDEX "ix_machine_user_groups_machine_group_id" ON "machine_user_groups" ("machine_group_id");

CREATE TABLE "notifications" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "machine_id" bigint REFERENCES machines(id) ON DELETE SET NULL,
  "notification_type" notification_type_enum NOT NULL,
  "title" varchar(255) NOT NULL,
  "level" notification_level_enum NOT NULL DEFAULT 'info',
  "content" text NOT NULL,
  "metadata" jsonb NOT NULL DEFAULT ('{}'),
  "read_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_notifications_machine_id" ON "notifications" ("machine_id");
CREATE INDEX "ix_notifications_notification_type" ON "notifications" ("notification_type");
CREATE INDEX "ix_notifications_client_id_created_at" ON "notifications" ("client_id", "created_at");

CREATE TABLE "user_notifications" (
  "id" bigserial PRIMARY KEY,
  "notification_type" notification_type_enum NOT NULL,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "email" bool NOT NULL DEFAULT false,
  "sms" bool NOT NULL DEFAULT false,
  "push" bool NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_user_notifications_notification_type_user_id" ON "user_notifications" ("notification_type", "user_id");
CREATE INDEX "ix_user_notifications_user_id" ON "user_notifications" ("user_id");

CREATE TABLE "notification_usage" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "machine_id" bigint REFERENCES machines(id) ON DELETE SET NULL,
  "notification_type" notification_type_enum NOT NULL,
  "channel" notification_channel_enum NOT NULL,
  "delivered" bool NOT NULL DEFAULT false,
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_notification_usage_client_id" ON "notification_usage" ("client_id");
CREATE INDEX "ix_notification_usage_created_at" ON "notification_usage" ("created_at");
CREATE INDEX "ix_notification_usage_notification_type" ON "notification_usage" ("notification_type");
CREATE INDEX "ix_notification_usage_transaction_id" ON "notification_usage" ("transaction_id");
CREATE INDEX "ix_notification_usage_user_id" ON "notification_usage" ("user_id");
CREATE INDEX "ix_notification_usage_machine_id" ON "notification_usage" ("machine_id");

CREATE TABLE "payments" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "payment_method_id" bigint REFERENCES payment_methods(id) ON DELETE SET NULL,
  "provider_payment_id" varchar(255),
  "payment_intent_id" varchar(255),
  "reference_token" varchar(100) NOT NULL,
  "amount" numeric(12,2) NOT NULL,
  "currency" varchar(10) NOT NULL,
  "status" payment_status_enum NOT NULL DEFAULT 'pending',
  "error_code" varchar(100),
  "error_message" text,
  "receipt" text,
  "receipt_url" text,
  "receipt_number" varchar(100),
  "metadata" jsonb NOT NULL DEFAULT ('{}'),
  "authorized_at" timestamptz,
  "captured_at" timestamptz,
  "failed_at" timestamptz,
  "canceled_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "payments_amount_check" CHECK ("amount" >= 0)
);
CREATE INDEX "ix_payments_transaction_id" ON "payments" ("transaction_id");
CREATE INDEX "ix_payments_payment_method_id" ON "payments" ("payment_method_id");
CREATE INDEX "ix_payments_reference_token" ON "payments" ("reference_token");
CREATE INDEX "ix_payments_provider_payment_id" ON "payments" ("provider_payment_id");
CREATE INDEX "ix_payments_status" ON "payments" ("status");
CREATE UNIQUE INDEX "ix_payments_payment_method_id_reference_token" ON "payments" ("payment_method_id", "reference_token");

CREATE TABLE "refunds" (
  "id" bigserial PRIMARY KEY,
  "payment_id" bigint NOT NULL REFERENCES payments(id) ON DELETE CASCADE,
  "amount" numeric(12,2) NOT NULL,
  "status" refund_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "receipt" text,
  "receipt_url" text,
  "refunded_by_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "metadata" jsonb NOT NULL DEFAULT ('{}'),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "refunds_amount_check" CHECK ("amount" > 0)
);
CREATE INDEX "ix_refunds_payment_id" ON "refunds" ("payment_id");
CREATE INDEX "ix_refunds_refunded_by_id" ON "refunds" ("refunded_by_id");
CREATE INDEX "ix_refunds_status" ON "refunds" ("status");

CREATE TABLE "payment_methods" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "config_id" bigint REFERENCES payment_method_configs(id) ON DELETE SET NULL,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE UNIQUE INDEX "ix_payment_methods_machine_id_config_id" ON "payment_methods" ("machine_id", "config_id");
CREATE INDEX "ix_payment_methods_config_id" ON "payment_methods" ("config_id");

CREATE TABLE "payment_method_configs" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "machine_group_id" bigint REFERENCES machine_groups(id) ON DELETE SET NULL,
  "name" varchar(100) NOT NULL,
  "method" payment_method_enum NOT NULL,
  "is_cancelable" bool NOT NULL DEFAULT false,
  "is_auto_refundable" bool NOT NULL DEFAULT false,
  "refund_type" refund_type_enum NOT NULL DEFAULT 'none',
  "refund_limit_type" refund_limit_type_enum NOT NULL DEFAULT 'none',
  "refund_limit_value" integer,
  "enabled" bool NOT NULL DEFAULT true,
  "metadata_encrypted" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "payment_method_configs_refund_limit_value_check" CHECK ("refund_limit_value" IS NULL OR "refund_limit_value" >= 0)
);
CREATE UNIQUE INDEX "ix_payment_method_configs_client_id_name" ON "payment_method_configs" ("client_id", "name");
CREATE INDEX "ix_payment_method_configs_machine_group_id" ON "payment_method_configs" ("machine_group_id");

CREATE TABLE "pricing_schedules" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint REFERENCES clients(id) ON DELETE SET NULL,
  "name" varchar(255) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_pricing_schedules_client_id" ON "pricing_schedules" ("client_id");

CREATE TABLE "pricing_schedule_items" (
  "id" bigserial PRIMARY KEY,
  "schedule_id" bigint NOT NULL REFERENCES pricing_schedules(id) ON DELETE CASCADE,
  "start_at" timestamptz NOT NULL,
  "end_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_pricing_schedule_items_schedule_id" ON "pricing_schedule_items" ("schedule_id");
CREATE INDEX "ix_pricing_schedule_items_schedule_id_start_at_end_at" ON "pricing_schedule_items" ("schedule_id", "start_at", "end_at");

CREATE TABLE "contracts" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "client_id" bigint REFERENCES clients(id) ON DELETE CASCADE,
  "machine_group_id" bigint REFERENCES machine_groups(id) ON DELETE CASCADE,
  "contract_code" varchar(255) NOT NULL,
  "status" user_contract_status_enum NOT NULL DEFAULT 'active',
  "email" varchar(255),
  "name" varchar(255),
  "company" varchar(255),
  "phone" varchar(50),
  "address" text,
  "expiry_date" timestamptz,
  "max_cylinders" integer,
  "price" numeric(12,2),
  "renewal_period" interval,
  "renewal_price" numeric(12,2),
  "max_enabled_cylinders" integer,
  "alter_cylinder" bool NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_contracts_user_id" ON "contracts" ("user_id");
CREATE INDEX "ix_contracts_client_code" ON "contracts" ("contract_code", "client_id");
CREATE INDEX "ix_contracts_group_code" ON "contracts" ("contract_code", "machine_group_id");

CREATE TABLE "contract_usage" (
  "id" bigserial PRIMARY KEY,
  "contract_id" bigint NOT NULL REFERENCES contracts(id) ON DELETE CASCADE,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "redeemed" bool NOT NULL DEFAULT false,
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "contract_cylinders" (
  "id" bigserial PRIMARY KEY,
  "contract_id" bigint NOT NULL REFERENCES contracts(id) ON DELETE CASCADE,
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "error" text,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_contract_cylinders_contract_id" ON "contract_cylinders" ("contract_id");
CREATE INDEX "ix_contract_cylinders_enabled" ON "contract_cylinders" ("contract_id", "enabled");

CREATE TABLE "contract_renewals" (
  "id" bigserial PRIMARY KEY,
  "contract_id" bigint NOT NULL REFERENCES contracts(id) ON DELETE CASCADE,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "expiry_date" timestamptz NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "external_contract_usage" (
  "id" bigserial PRIMARY KEY,
  "contract_code" varchar(255),
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "redeemed" bool NOT NULL DEFAULT false,
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_external_contract_usage_transaction_id" ON "external_contract_usage" ("transaction_id");
CREATE INDEX "ix_external_contract_usage_contract_code" ON "external_contract_usage" ("contract_code");

CREATE TABLE "vouchers" (
  "id" bigserial PRIMARY KEY,
  "price_id" bigint REFERENCES prices(id) ON DELETE SET NULL,
  "machine_group_id" bigint REFERENCES machine_groups(id) ON DELETE SET NULL,
  "schedule_id" bigint REFERENCES pricing_schedules(id) ON DELETE SET NULL,
  "amount" numeric(12,2) NOT NULL,
  "reason" varchar(255),
  "count" integer NOT NULL,
  "code" varchar(255),
  "can_stack" bool NOT NULL DEFAULT false,
  "enabled" bool NOT NULL DEFAULT true,
  "used_count" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,
  CONSTRAINT "vouchers_amount_check" CHECK ("amount" >= 0),
  CONSTRAINT "vouchers_count_check" CHECK ("count" >= 0),
  CONSTRAINT "vouchers_used_count_check" CHECK ("used_count" >= 0 AND "used_count" <= "count")
);
CREATE UNIQUE INDEX "ix_vouchers_price_id_schedule_id_code" ON "vouchers" ("price_id", "schedule_id", "code");
CREATE INDEX "ix_vouchers_machine_group_id" ON "vouchers" ("machine_group_id");
CREATE INDEX "ix_vouchers_schedule_id" ON "vouchers" ("schedule_id");
CREATE INDEX "ix_vouchers_code" ON "vouchers" ("code");

CREATE TABLE "external_voucher_usage" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "voucher_code" varchar(255),
  "redeemed" bool NOT NULL DEFAULT false,
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_external_voucher_usage_transaction_id" ON "external_voucher_usage" ("transaction_id");
CREATE INDEX "ix_external_voucher_usage_voucher_code" ON "external_voucher_usage" ("voucher_code");

CREATE TABLE "voucher_usage" (
  "id" bigserial PRIMARY KEY,
  "voucher_id" bigint REFERENCES vouchers(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "redeemed" bool NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_voucher_usage_voucher_id_user_id_transaction_id" ON "voucher_usage" ("voucher_id", "user_id", "transaction_id");
CREATE INDEX "ix_voucher_usage_user_id" ON "voucher_usage" ("user_id");
CREATE INDEX "ix_voucher_usage_transaction_id" ON "voucher_usage" ("transaction_id");

CREATE TABLE "voucher_cylinders" (
  "id" bigserial PRIMARY KEY,
  "voucher_id" bigint REFERENCES vouchers(id) ON DELETE CASCADE,
  "cylinder_id" bigint REFERENCES cylinders(id) ON DELETE CASCADE,
  "count" integer NOT NULL DEFAULT 1,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "voucher_cylinders_count_check" CHECK ("count" > 0)
);
CREATE UNIQUE INDEX "ix_voucher_cylinders_voucher_id_cylinder_id" ON "voucher_cylinders" ("voucher_id", "cylinder_id");
CREATE INDEX "ix_voucher_cylinders_cylinder_id" ON "voucher_cylinders" ("cylinder_id");

CREATE TABLE "voucher_machine_groups" (
  "id" bigserial PRIMARY KEY,
  "voucher_id" bigint REFERENCES vouchers(id) ON DELETE CASCADE,
  "machine_group_id" bigint REFERENCES machine_groups(id) ON DELETE CASCADE,
  "count" integer,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "voucher_machine_groups_count_check" CHECK ("count" IS NULL OR "count" > 0)
);
CREATE UNIQUE INDEX "ix_voucher_machine_groups_voucher_id_machine_group_id" ON "voucher_machine_groups" ("voucher_id", "machine_group_id");
CREATE INDEX "ix_voucher_machine_groups_machine_group_id" ON "voucher_machine_groups" ("machine_group_id");

CREATE TABLE "voucher_payment_methods" (
  "id" bigserial PRIMARY KEY,
  "voucher_id" bigint REFERENCES vouchers(id) ON DELETE CASCADE,
  "payment_method_id" bigint REFERENCES payment_methods(id) ON DELETE CASCADE,
  "count" integer,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "voucher_payment_methods_count_check" CHECK ("count" IS NULL OR "count" > 0)
);
CREATE UNIQUE INDEX "ix_voucher_payment_methods_voucher_id_payment_method_id" ON "voucher_payment_methods" ("voucher_id", "payment_method_id");
CREATE INDEX "ix_voucher_payment_methods_payment_method_id" ON "voucher_payment_methods" ("payment_method_id");

CREATE TABLE "prices" (
  "id" bigserial PRIMARY KEY,
  "in_cylinder_id" bigint REFERENCES cylinders(id) ON DELETE CASCADE,
  "out_cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "machine_group_id" bigint NOT NULL REFERENCES machine_groups(id) ON DELETE CASCADE,
  "schedule_id" bigint REFERENCES pricing_schedules(id) ON DELETE CASCADE,
  "name" varchar(255),
  "amount" numeric(12,2) NOT NULL,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,

  CONSTRAINT "prices_amount_check" CHECK ("amount" >= 0)
);
CREATE UNIQUE INDEX "ix_prices_in_cylinder_id_out_cylinder_id_machine_group_id_schedule_id" ON "prices" ("in_cylinder_id", "out_cylinder_id", "machine_group_id", "schedule_id");
CREATE INDEX "ix_prices_out_cylinder_id" ON "prices" ("out_cylinder_id");
CREATE INDEX "ix_prices_machine_group_id" ON "prices" ("machine_group_id");
CREATE INDEX "ix_prices_schedule_id" ON "prices" ("schedule_id");

CREATE TABLE "price_history" (
  "id" bigserial PRIMARY KEY,
  "price_id" bigint NOT NULL REFERENCES prices(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "amount" numeric(12,2) NOT NULL,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_price_history_user_id" ON "price_history" ("user_id");
CREATE INDEX "ix_price_history_price_id_created_at" ON "price_history" ("price_id", "created_at");

CREATE TABLE "reserves" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "in_cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "out_cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "chamber_id" bigint REFERENCES chambers(id) ON DELETE SET NULL,
  "expires_at" timestamptz,
  "used_at" timestamptz,
  "canceled_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_reserves_machine_id_out_cylinder_id" ON "reserves" ("machine_id", "out_cylinder_id");
CREATE INDEX "ix_reserves_expires_at" ON "reserves" ("expires_at");
CREATE INDEX "ix_reserves_user_id" ON "reserves" ("user_id");
CREATE INDEX "ix_reserves_transaction_id" ON "reserves" ("transaction_id");
CREATE INDEX "ix_reserves_chamber_id" ON "reserves" ("chamber_id");

CREATE TABLE "transactions" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "in_cylinder_id" bigint REFERENCES cylinders(id) ON DELETE SET NULL,
  "out_cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "in_chamber_id" bigint REFERENCES chambers(id) ON DELETE SET NULL,
  "out_chamber_id" bigint REFERENCES chambers(id) ON DELETE SET NULL,
  "abort_reason" text,
  "final_price" numeric(12,2) NOT NULL,
  "type" transaction_type_enum NOT NULL,
  "requested_price" numeric(12,2),
  "delivery_status" delivery_status_enum NOT NULL DEFAULT 'pending',
  "in_cylinder_status" in_cylinder_status_enum NOT NULL DEFAULT 'not_applicable',
  "payment_status" transaction_payment_status_enum NOT NULL DEFAULT 'pending',
  "status" transaction_status_enum NOT NULL DEFAULT 'active',
  "retry_code" varchar(50),
  "metadata" jsonb NOT NULL DEFAULT ('{}'),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "transactions_in_cylinder_id_check" CHECK (
    ("type" = 'purchase' AND "in_cylinder_id" IS NULL) OR ("type" = 'exchange' AND "in_cylinder_id" IS NOT NULL)
  ),
  CONSTRAINT "transactions_requested_price_check" CHECK ("requested_price" IS NULL OR "requested_price" >= 0)
);
CREATE INDEX "ix_transactions_created_at" ON "transactions" ("created_at");
CREATE INDEX "ix_transactions_user_id" ON "transactions" ("user_id");
CREATE INDEX "ix_transactions_creator_id" ON "transactions" ("creator_id");
CREATE INDEX "ix_transactions_in_cylinder_id" ON "transactions" ("in_cylinder_id");
CREATE INDEX "ix_transactions_out_cylinder_id" ON "transactions" ("out_cylinder_id");
CREATE INDEX "ix_transactions_in_chamber_id" ON "transactions" ("in_chamber_id");
CREATE INDEX "ix_transactions_out_chamber_id" ON "transactions" ("out_chamber_id");
CREATE INDEX "ix_transactions_machine_id_created_at" ON "transactions" ("machine_id", "created_at");

CREATE TABLE "transaction_sources" (
  "transaction_id" bigint PRIMARY KEY REFERENCES transactions(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "creator_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "source" transaction_source_enum NOT NULL
);
CREATE INDEX "ix_transaction_sources_user_id" ON "transaction_sources" ("user_id");
CREATE INDEX "ix_transaction_sources_creator_id" ON "transaction_sources" ("creator_id");

CREATE TABLE "transaction_actions" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "action" transaction_action_enum NOT NULL,
  "status" transaction_action_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "metadata" jsonb NOT NULL DEFAULT ('{}'),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_transaction_actions_transaction_id_created_at" ON "transaction_actions" ("transaction_id", "created_at");

CREATE TABLE "transaction_feedbacks" (
  "transaction_id" bigint PRIMARY KEY REFERENCES transactions(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "score" integer NOT NULL,
  "comment" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),

  CONSTRAINT "transaction_feedbacks_score_check" CHECK ("score" BETWEEN 1 AND 5)
);
CREATE INDEX "ix_transaction_feedbacks_user_id" ON "transaction_feedbacks" ("user_id");

CREATE TABLE "transaction_prices" (
  "transaction_id" bigint PRIMARY KEY REFERENCES transactions(id) ON DELETE CASCADE,
  "price_id" bigint REFERENCES prices(id) ON DELETE SET NULL,
  "amount" numeric(12,2) NOT NULL,
  "currency" varchar(10) NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_transaction_prices_price_id" ON "transaction_prices" ("price_id");

CREATE TABLE "price_adjustments" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "type" price_adjustment_type_enum NOT NULL,
  "amount" numeric(12,2) NOT NULL,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_price_adjustments_transaction_id" ON "price_adjustments" ("transaction_id");

CREATE TABLE "transaction_notes" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "note" text NOT NULL,
  "is_public" bool NOT NULL DEFAULT true,
  "show" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE INDEX "ix_transaction_notes_transaction_id" ON "transaction_notes" ("transaction_id");
CREATE INDEX "ix_transaction_notes_user_id" ON "transaction_notes" ("user_id");

CREATE TABLE "users" (
  "id" bigserial PRIMARY KEY,
  "name" varchar(255) NOT NULL,
  "email" varchar(255) NOT NULL UNIQUE,
  "email_verified" bool NOT NULL DEFAULT false,
  "phone" varchar(50),
  "phone_verified" bool NOT NULL DEFAULT false,
  "password_hash" varchar(255) NOT NULL,
  "two_factor_type" two_factor_type_enum NOT NULL DEFAULT 'none',
  "totp_secret_encrypted" text,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE UNIQUE INDEX "ix_users_email_lower" ON "users" ((lower("email")));
CREATE INDEX "ix_users_name" ON "users" ("name");

CREATE TABLE "user_logins" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "machine_id" bigint REFERENCES machines(id) ON DELETE SET NULL,
  "refresh_token" varchar(255) NOT NULL,
  "last_refreshed_at" timestamptz,
  "error" text,
  "two_factor_type" two_factor_type_enum,
  "two_factor_authenticated" bool,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE UNIQUE INDEX "ix_user_logins_user_id_created_at" ON "user_logins" ("user_id", "created_at");
CREATE INDEX "ix_user_logins_machine_id" ON "user_logins" ("machine_id");

CREATE TABLE "user_roles" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "client_id" bigint REFERENCES clients(id) ON DELETE CASCADE,
  "group_id" bigint REFERENCES user_groups(id) ON DELETE CASCADE,
  "role" user_role_enum NOT NULL,
  "read_only" bool NOT NULL DEFAULT false,
  "default_pin" varchar(50),
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE UNIQUE INDEX "ix_user_roles_user_id_client_id_group_id_role" ON "user_roles" ("user_id", "client_id", "group_id", "role");
CREATE INDEX "ix_user_roles_client_id" ON "user_roles" ("client_id");
CREATE INDEX "ix_user_roles_group_id" ON "user_roles" ("group_id");

CREATE TABLE "user_groups" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  "name" varchar(255) NOT NULL,
  "read_only" bool NOT NULL DEFAULT false,
  "enabled" bool NOT NULL DEFAULT true,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE UNIQUE INDEX "ix_user_groups_client_id_name" ON "user_groups" ("client_id", "name");

CREATE TABLE "wishlists" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  "cylinder_id" bigint NOT NULL REFERENCES cylinders(id) ON DELETE CASCADE,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);
CREATE UNIQUE INDEX "ix_wishlists_user_id_cylinder_id_machine_id" ON "wishlists" ("user_id", "cylinder_id", "machine_id");
CREATE INDEX "ix_wishlists_cylinder_id" ON "wishlists" ("cylinder_id");
CREATE INDEX "ix_wishlists_machine_id" ON "wishlists" ("machine_id");

CREATE TABLE "commands" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  "transaction_id" bigint REFERENCES transactions(id) ON DELETE SET NULL,
  "user_id" bigint REFERENCES users(id) ON DELETE SET NULL,
  "command" varchar(100) NOT NULL,
  "data" jsonb NOT NULL DEFAULT ('{}'),
  "response" text,
  "sent_at" timestamptz,
  "responded_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);
CREATE INDEX "ix_commands_machine_id" ON "commands" ("machine_id");
CREATE INDEX "ix_commands_transaction_id" ON "commands" ("transaction_id");
CREATE INDEX "ix_commands_user_id" ON "commands" ("user_id");

CREATE TABLE "transaction_sync_configs" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint REFERENCES "clients" ("id") ON DELETE CASCADE,
  "machine_group_id" bigint REFERENCES "machine_groups" ("id") ON DELETE CASCADE,
  "machine_id" bigint REFERENCES "machines" ("id") ON DELETE CASCADE,
  "enabled" boolean NOT NULL DEFAULT true,
  "url" text,
  "api_key_secret_encrypted" text,
  "username_secret_encrypted" text,
  "password_secret_encrypted" text,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now(),
  "deleted_at" timestamptz,
  CONSTRAINT "transaction_sync_configs_exactly_one_owner"
    CHECK (
      num_nonnulls("client_id", "machine_group_id", "machine_id") = 1
    )
);

CREATE UNIQUE INDEX "ix_transaction_sync_configs_client"
ON "transaction_sync_configs" ("client_id")
WHERE "client_id" IS NOT NULL AND "deleted_at" IS NULL;

CREATE UNIQUE INDEX "ix_transaction_sync_configs_machine_group"
ON "transaction_sync_configs" ("machine_group_id")
WHERE "machine_group_id" IS NOT NULL AND "deleted_at" IS NULL;

CREATE UNIQUE INDEX "ix_transaction_sync_configs_machine"
ON "transaction_sync_configs" ("machine_id")
WHERE "machine_id" IS NOT NULL AND "deleted_at" IS NULL;

CREATE TABLE "image_collections" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint REFERENCES "users" ("id") ON DELETE SET NULL,
  "machine_id" bigint REFERENCES "machines" ("id") ON DELETE SET NULL,
  "status" collection_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "name" varchar(255),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz
);

CREATE INDEX "ix_image_collections_user_id" ON "image_collections" USING BTREE ("user_id");
CREATE INDEX "ix_image_collections_machine_id" ON "image_collections" USING BTREE ("machine_id");

CREATE TABLE "image_collection_items" (
  "id" bigserial PRIMARY KEY,
  "collection_id" bigint NOT NULL REFERENCES "image_collections" ("id") ON DELETE CASCADE,
  "status" collection_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "image_url" varchar(255),
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE INDEX "ix_image_collection_items_collection_id" ON "image_collection_items" USING BTREE ("collection_id");

CREATE TABLE "transaction_sync_requests" (
  "id" bigserial PRIMARY KEY,
  "user_id" bigint NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
  "request_type" sync_request_type_enum,
  "name" varchar(255) NOT NULL,
  "status" sync_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE INDEX "ix_transaction_sync_requests_user_id" ON "transaction_sync_requests" USING BTREE ("user_id");

CREATE TABLE "transaction_sync_items" (
  "id" bigserial PRIMARY KEY,
  "transaction_id" bigint NOT NULL REFERENCES "transactions" ("id") ON DELETE CASCADE,
  "sync_id" bigint REFERENCES "transaction_sync_requests" ("id") ON DELETE CASCADE,
  "status" sync_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE INDEX "ix_transaction_sync_items_transaction_id" ON "transaction_sync_items" USING BTREE ("transaction_id");
CREATE INDEX "ix_transaction_sync_items_sync_id" ON "transaction_sync_items" USING BTREE ("sync_id");

CREATE TABLE "inventory_sync_configs" (
  "id" bigserial PRIMARY KEY,
  "client_id" bigint REFERENCES "clients" ("id") ON DELETE CASCADE,
  "machine_group_id" bigint REFERENCES "machine_groups" ("id") ON DELETE CASCADE,
  "machine_id" bigint REFERENCES "machines" ("id") ON DELETE CASCADE,
  "enabled" bool NOT NULL DEFAULT true,
  "url" varchar(255),
  "api_key_secret_encrypted" text,
  "username_secret_encrypted" text,
  "password_secret_encrypted" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "deleted_at" timestamptz,
  CONSTRAINT "inventory_sync_configs_exactly_one_owner"
    CHECK (
      num_nonnulls("client_id", "machine_group_id", "machine_id") = 1
    )
);

CREATE UNIQUE INDEX "ix_inventory_sync_configs_client" ON "inventory_sync_configs" ("client_id")
WHERE "client_id" IS NOT NULL AND "deleted_at" IS NULL;

CREATE UNIQUE INDEX "ix_inventory_sync_configs_machine_group" ON "inventory_sync_configs" ("machine_group_id")
WHERE "machine_group_id" IS NOT NULL AND "deleted_at" IS NULL;

CREATE UNIQUE INDEX "ix_inventory_sync_configs_machine" ON "inventory_sync_configs" ("machine_id")
WHERE "machine_id" IS NOT NULL AND "deleted_at" IS NULL;

CREATE TABLE "inventory_syncs" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES "machines" ("id") ON DELETE CASCADE,
  "user_id" bigint REFERENCES "users" ("id") ON DELETE CASCADE,
  "status" sync_status_enum NOT NULL DEFAULT 'pending',
  "error" text,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE INDEX "ix_inventory_syncs_machine_id" ON "inventory_syncs" USING BTREE ("machine_id");
CREATE INDEX "ix_inventory_syncs_user_id" ON "inventory_syncs" USING BTREE ("user_id");

CREATE TABLE "machine_daily_metrics" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES "machines" ("id") ON DELETE CASCADE,
  "date" date NOT NULL,
  "available_seconds" integer NOT NULL DEFAULT 0,
  "unavailable_seconds" integer NOT NULL DEFAULT 0,
  "transaction_count" integer NOT NULL DEFAULT 0,
  "successful_transaction_count" integer NOT NULL DEFAULT 0,
  "failed_transaction_count" integer NOT NULL DEFAULT 0,
  "revenue_amount" numeric(12,2) NOT NULL DEFAULT 0,

  CONSTRAINT "machine_daily_metrics_available_seconds_check" CHECK ("available_seconds" >= 0),
  CONSTRAINT "machine_daily_metrics_unavailable_seconds_check" CHECK ("unavailable_seconds" >= 0),
  CONSTRAINT "machine_daily_metrics_transaction_count_check" CHECK ("transaction_count" >= 0),
  CONSTRAINT "machine_daily_metrics_successful_transaction_count_check" CHECK ("successful_transaction_count" >= 0 AND "successful_transaction_count" <= "transaction_count"),
  CONSTRAINT "machine_daily_metrics_failed_transaction_count_check" CHECK ("failed_transaction_count" >= 0 AND "failed_transaction_count" <= "transaction_count"),
  CONSTRAINT "machine_daily_metrics_revenue_amount_check" CHECK ("revenue_amount" >= 0)
);

CREATE UNIQUE INDEX "ix_machine_daily_metrics_machine_id_date" ON "machine_daily_metrics" ("machine_id", "date");
CREATE INDEX "ix_machine_daily_metrics_machine_id_date" ON "machine_daily_metrics" USING BTREE ("machine_id", "date");

CREATE TABLE "machine_cylinder_daily_metrics" (
  "id" bigserial PRIMARY KEY,
  "machine_id" bigint NOT NULL REFERENCES "machines" ("id") ON DELETE CASCADE,
  "cylinder_id" bigint NOT NULL REFERENCES "cylinders" ("id") ON DELETE CASCADE,
  "date" date NOT NULL,
  "available_seconds" integer NOT NULL DEFAULT 0,
  "unavailable_seconds" integer NOT NULL DEFAULT 0,
  "min_quantity" integer,
  "max_quantity" integer,
  "min_purchasable" integer NOT NULL DEFAULT 0,
  "max_purchasable" integer NOT NULL DEFAULT 0,
  "min_exchangeable" integer NOT NULL DEFAULT 0,
  "max_exchangeable" integer NOT NULL DEFAULT 0,

  CONSTRAINT "machine_cylinder_daily_metrics_available_seconds_check" CHECK ("available_seconds" >= 0),
  CONSTRAINT "machine_cylinder_daily_metrics_unavailable_seconds_check" CHECK ("unavailable_seconds" >= 0),
  CONSTRAINT "machine_cylinder_daily_metrics_min_quantity_check" CHECK ("min_quantity" IS NULL OR "min_quantity" >= 0),
  CONSTRAINT "machine_cylinder_daily_metrics_max_quantity_check" CHECK ("max_quantity" IS NULL OR "max_quantity" >= COALESCE("min_quantity", 0)),
  CONSTRAINT "machine_cylinder_daily_metrics_min_purchasable_check" CHECK ("min_purchasable" >= 0),
  CONSTRAINT "machine_cylinder_daily_metrics_max_purchasable_check" CHECK ("max_purchasable" >= "min_purchasable"),
  CONSTRAINT "machine_cylinder_daily_metrics_min_exchangeable_check" CHECK ("min_exchangeable" >= 0),
  CONSTRAINT "machine_cylinder_daily_metrics_max_exchangeable_check" CHECK ("max_exchangeable" >= "min_exchangeable")
);

CREATE UNIQUE INDEX "ix_machine_cylinder_daily_metrics_machine_id_cylinder_id_date" ON "machine_cylinder_daily_metrics" ("machine_id", "cylinder_id", "date");
CREATE INDEX "ix_machine_cylinder_daily_metrics_machine_id_cylinder_id_date" ON "machine_cylinder_daily_metrics" USING BTREE ("machine_id", "cylinder_id", "date");

COMMIT;