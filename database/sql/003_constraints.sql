BEGIN;

ALTER TABLE order_service.customers
    ADD CONSTRAINT ck_order_customers_contacts_object CHECK (jsonb_typeof(verified_contact_channels) = 'array'),
    ADD CONSTRAINT ck_order_customers_privacy_object CHECK (privacy_metadata IS NULL OR jsonb_typeof(privacy_metadata) = 'object'),
    ADD CONSTRAINT ck_order_customers_version CHECK (version >= 1),
    ADD CONSTRAINT ck_order_customers_timestamps CHECK (updated_at >= created_at AND (deleted_at IS NULL OR deleted_at >= created_at));

ALTER TABLE order_service.addresses
    ADD CONSTRAINT fk_order_addresses_customer FOREIGN KEY (customer_id) REFERENCES order_service.customers(id),
    ADD CONSTRAINT ck_order_addresses_country CHECK (country_code ~ '^[A-Z]{2}$'),
    ADD CONSTRAINT ck_order_addresses_validation CHECK (validation_status IN ('VALIDATED', 'UNVALIDATED')),
    ADD CONSTRAINT ck_order_addresses_coordinates CHECK ((latitude IS NULL) = (longitude IS NULL) AND (latitude IS NULL OR latitude BETWEEN -90 AND 90) AND (longitude IS NULL OR longitude BETWEEN -180 AND 180)),
    ADD CONSTRAINT ck_order_addresses_version CHECK (version >= 1),
    ADD CONSTRAINT ck_order_addresses_timestamps CHECK (updated_at >= created_at AND (deleted_at IS NULL OR deleted_at >= created_at));

ALTER TABLE order_service.orders
    ADD CONSTRAINT fk_order_orders_customer FOREIGN KEY (customer_id) REFERENCES order_service.customers(id),
    ADD CONSTRAINT uq_order_orders_id_customer UNIQUE (id, customer_id),
    ADD CONSTRAINT ck_order_orders_address_object CHECK (jsonb_typeof(address_snapshot) = 'object'),
    ADD CONSTRAINT ck_order_orders_status CHECK (status IN ('CREATED', 'PAYMENT_PENDING', 'AUTHORIZED', 'PREPARING', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY', 'DELIVERED', 'COMPLETED', 'PAYMENT_FAILED', 'PREPARATION_FAILED', 'DELIVERY_FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_order_orders_amount CHECK (fulfillment_amount >= 0),
    ADD CONSTRAINT ck_order_orders_currency CHECK (currency ~ '^[A-Z]{3}$'),
    ADD CONSTRAINT ck_order_orders_version CHECK (version >= 1),
    ADD CONSTRAINT ck_order_orders_timestamps CHECK (updated_at >= created_at AND (cancellation_requested_at IS NULL OR cancellation_requested_at >= created_at) AND (cancelled_at IS NULL OR cancelled_at >= created_at) AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_order_orders_cancelled_combination CHECK ((status = 'CANCELLED') = (cancelled_at IS NOT NULL)),
    ADD CONSTRAINT ck_order_orders_completed_combination CHECK ((status = 'COMPLETED') = (completed_at IS NOT NULL));

ALTER TABLE order_service.order_items
    ADD CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES order_service.orders(id),
    ADD CONSTRAINT uq_order_items_order_product UNIQUE (order_id, external_product_reference),
    ADD CONSTRAINT ck_order_items_quantity CHECK (quantity BETWEEN 1 AND 10000),
    ADD CONSTRAINT ck_order_items_handling_object CHECK (handling_metadata IS NULL OR jsonb_typeof(handling_metadata) = 'object');

ALTER TABLE order_service.order_history
    ADD CONSTRAINT fk_order_history_order FOREIGN KEY (aggregate_id) REFERENCES order_service.orders(id),
    ADD CONSTRAINT ck_order_history_previous_status CHECK (previous_status IS NULL OR previous_status IN ('CREATED', 'PAYMENT_PENDING', 'AUTHORIZED', 'PREPARING', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY', 'DELIVERED', 'COMPLETED', 'PAYMENT_FAILED', 'PREPARATION_FAILED', 'DELIVERY_FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_order_history_new_status CHECK (new_status IN ('CREATED', 'PAYMENT_PENDING', 'AUTHORIZED', 'PREPARING', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY', 'DELIVERED', 'COMPLETED', 'PAYMENT_FAILED', 'PREPARATION_FAILED', 'DELIVERY_FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_order_history_change CHECK (previous_status IS NULL OR previous_status <> new_status),
    ADD CONSTRAINT ck_order_history_metadata_object CHECK (metadata IS NULL OR jsonb_typeof(metadata) = 'object');

ALTER TABLE payment_service.payments
    ADD CONSTRAINT uq_payment_order UNIQUE (order_id),
    ADD CONSTRAINT uq_payment_provider_idempotency UNIQUE (provider_idempotency_key),
    ADD CONSTRAINT ck_payment_status CHECK (status IN ('PENDING', 'AUTHORIZED', 'VOID_PENDING', 'FAILED', 'VOIDED', 'CANCELLED')),
    ADD CONSTRAINT ck_payment_amount CHECK (fulfillment_amount >= 0),
    ADD CONSTRAINT ck_payment_currency CHECK (currency ~ '^[A-Z]{3}$'),
    ADD CONSTRAINT ck_payment_version CHECK (version >= 1),
    ADD CONSTRAINT ck_payment_timestamps CHECK (updated_at >= created_at AND (authorized_at IS NULL OR authorized_at >= created_at) AND (void_requested_at IS NULL OR void_requested_at >= created_at) AND (voided_at IS NULL OR voided_at >= COALESCE(void_requested_at, created_at)) AND (reconciliation_completed_at IS NULL OR reconciliation_completed_at >= reconciliation_started_at)),
    ADD CONSTRAINT ck_payment_authorization_data CHECK ((status IN ('AUTHORIZED', 'VOID_PENDING', 'VOIDED')) = (authorized_at IS NOT NULL)),
    ADD CONSTRAINT ck_payment_void_data CHECK ((status = 'VOIDED') = (voided_at IS NOT NULL)),
    ADD CONSTRAINT ck_payment_failure_data CHECK (status <> 'FAILED' OR failure_reason_category IS NOT NULL);

ALTER TABLE payment_service.payment_history
    ADD CONSTRAINT fk_payment_history_payment FOREIGN KEY (aggregate_id) REFERENCES payment_service.payments(id),
    ADD CONSTRAINT ck_payment_history_previous_status CHECK (previous_status IS NULL OR previous_status IN ('PENDING', 'AUTHORIZED', 'VOID_PENDING', 'FAILED', 'VOIDED', 'CANCELLED')),
    ADD CONSTRAINT ck_payment_history_new_status CHECK (new_status IN ('PENDING', 'AUTHORIZED', 'VOID_PENDING', 'FAILED', 'VOIDED', 'CANCELLED')),
    ADD CONSTRAINT ck_payment_history_change CHECK (previous_status IS NULL OR previous_status <> new_status),
    ADD CONSTRAINT ck_payment_history_metadata_object CHECK (metadata IS NULL OR jsonb_typeof(metadata) = 'object');

ALTER TABLE warehouse_service.preparations
    ADD CONSTRAINT uq_warehouse_preparation_order UNIQUE (order_id),
    ADD CONSTRAINT ck_warehouse_preparation_status CHECK (status IN ('NOT_STARTED', 'PREPARING', 'READY', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_warehouse_preparation_version CHECK (version >= 1),
    ADD CONSTRAINT ck_warehouse_preparation_timestamps CHECK (updated_at >= created_at AND (started_at IS NULL OR started_at >= created_at) AND (ready_at IS NULL OR ready_at >= started_at) AND (failed_at IS NULL OR failed_at >= COALESCE(started_at, created_at)) AND (cancelled_at IS NULL OR cancelled_at >= created_at)),
    ADD CONSTRAINT ck_warehouse_preparation_ready CHECK (status <> 'READY' OR (order_items_checked AND packaging_checked AND ready_at IS NOT NULL)),
    ADD CONSTRAINT ck_warehouse_preparation_failed CHECK (status <> 'FAILED' OR (failed_at IS NOT NULL AND failure_reason_category IS NOT NULL)),
    ADD CONSTRAINT ck_warehouse_preparation_cancelled CHECK ((status = 'CANCELLED') = (cancelled_at IS NOT NULL));

ALTER TABLE warehouse_service.preparation_history
    ADD CONSTRAINT fk_warehouse_history_preparation FOREIGN KEY (aggregate_id) REFERENCES warehouse_service.preparations(id),
    ADD CONSTRAINT ck_warehouse_history_previous_status CHECK (previous_status IS NULL OR previous_status IN ('NOT_STARTED', 'PREPARING', 'READY', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_warehouse_history_new_status CHECK (new_status IN ('NOT_STARTED', 'PREPARING', 'READY', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_warehouse_history_change CHECK (previous_status IS NULL OR previous_status <> new_status),
    ADD CONSTRAINT ck_warehouse_history_metadata_object CHECK (metadata IS NULL OR jsonb_typeof(metadata) = 'object');

ALTER TABLE delivery_service.deliveries
    ADD CONSTRAINT uq_delivery_order UNIQUE (order_id),
    ADD CONSTRAINT ck_delivery_address_object CHECK (jsonb_typeof(address_snapshot) = 'object'),
    ADD CONSTRAINT ck_delivery_status CHECK (status IN ('CREATED', 'ASSIGNING', 'ASSIGNED', 'ACCEPTED', 'PICKED_UP', 'DELIVERED', 'CONFIRMED', 'COMPLETED', 'ASSIGNMENT_FAILED', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_delivery_version CHECK (version >= 1),
    ADD CONSTRAINT ck_delivery_timestamps CHECK (updated_at >= created_at AND (picked_up_at IS NULL OR picked_up_at >= created_at) AND (delivered_at IS NULL OR delivered_at >= picked_up_at) AND (confirmed_at IS NULL OR confirmed_at >= delivered_at) AND (completed_at IS NULL OR completed_at >= confirmed_at) AND (cancelled_at IS NULL OR cancelled_at >= created_at)),
    ADD CONSTRAINT ck_delivery_pickup_data CHECK (status NOT IN ('PICKED_UP', 'DELIVERED', 'CONFIRMED', 'COMPLETED') OR (picked_up_at IS NOT NULL AND pickup_evidence_reference IS NOT NULL)),
    ADD CONSTRAINT ck_delivery_handoff_data CHECK (status NOT IN ('DELIVERED', 'CONFIRMED', 'COMPLETED') OR (delivered_at IS NOT NULL AND handoff_evidence_reference IS NOT NULL)),
    ADD CONSTRAINT ck_delivery_confirmation_data CHECK (status NOT IN ('CONFIRMED', 'COMPLETED') OR (confirmed_at IS NOT NULL AND confirmation_evidence_reference IS NOT NULL AND confirmation_actor_type IS NOT NULL)),
    ADD CONSTRAINT ck_delivery_completion_data CHECK ((status = 'COMPLETED') = (completed_at IS NOT NULL)),
    ADD CONSTRAINT ck_delivery_cancellation_data CHECK ((status = 'CANCELLED') = (cancelled_at IS NOT NULL)),
    ADD CONSTRAINT ck_delivery_failure_data CHECK (status <> 'FAILED' OR failure_reason_category IS NOT NULL);

ALTER TABLE delivery_service.delivery_history
    ADD CONSTRAINT fk_delivery_history_delivery FOREIGN KEY (aggregate_id) REFERENCES delivery_service.deliveries(id),
    ADD CONSTRAINT ck_delivery_history_previous_status CHECK (previous_status IS NULL OR previous_status IN ('CREATED', 'ASSIGNING', 'ASSIGNED', 'ACCEPTED', 'PICKED_UP', 'DELIVERED', 'CONFIRMED', 'COMPLETED', 'ASSIGNMENT_FAILED', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_delivery_history_new_status CHECK (new_status IN ('CREATED', 'ASSIGNING', 'ASSIGNED', 'ACCEPTED', 'PICKED_UP', 'DELIVERED', 'CONFIRMED', 'COMPLETED', 'ASSIGNMENT_FAILED', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_delivery_history_change CHECK (previous_status IS NULL OR previous_status <> new_status),
    ADD CONSTRAINT ck_delivery_history_metadata_object CHECK (metadata IS NULL OR jsonb_typeof(metadata) = 'object');

ALTER TABLE courier_service.couriers
    ADD CONSTRAINT uq_courier_identity_reference UNIQUE (identity_reference),
    ADD CONSTRAINT ck_courier_contact_object CHECK (jsonb_typeof(verified_contact) = 'object'),
    ADD CONSTRAINT ck_courier_status CHECK (status IN ('OFFLINE', 'AVAILABLE', 'RESERVED', 'BUSY', 'SUSPENDED')),
    ADD CONSTRAINT ck_courier_version CHECK (version >= 1),
    ADD CONSTRAINT ck_courier_timestamps CHECK (updated_at >= created_at AND (deleted_at IS NULL OR deleted_at >= created_at)),
    ADD CONSTRAINT ck_courier_commitment CHECK ((status IN ('RESERVED', 'BUSY')) = (current_commitment_reference IS NOT NULL));

ALTER TABLE courier_service.courier_reservations
    ADD CONSTRAINT fk_courier_reservation_courier FOREIGN KEY (courier_id) REFERENCES courier_service.couriers(id),
    ADD CONSTRAINT uq_courier_reservation_request UNIQUE (reservation_request_id),
    ADD CONSTRAINT ck_courier_reservation_outcome CHECK (num_nonnulls(reserved_at, rejected_at) = 1),
    ADD CONSTRAINT ck_courier_reservation_release CHECK (released_at IS NULL OR (reserved_at IS NOT NULL AND released_at >= reserved_at)),
    ADD CONSTRAINT ck_courier_reservation_rejection_reason CHECK (rejected_at IS NULL OR failure_reason_category IS NOT NULL),
    ADD CONSTRAINT ck_courier_reservation_timestamps CHECK (updated_at >= created_at);

ALTER TABLE courier_service.courier_history
    ADD CONSTRAINT fk_courier_history_courier FOREIGN KEY (aggregate_id) REFERENCES courier_service.couriers(id),
    ADD CONSTRAINT ck_courier_history_previous_status CHECK (previous_status IS NULL OR previous_status IN ('OFFLINE', 'AVAILABLE', 'RESERVED', 'BUSY', 'SUSPENDED')),
    ADD CONSTRAINT ck_courier_history_new_status CHECK (new_status IN ('OFFLINE', 'AVAILABLE', 'RESERVED', 'BUSY', 'SUSPENDED')),
    ADD CONSTRAINT ck_courier_history_change CHECK (previous_status IS NULL OR previous_status <> new_status),
    ADD CONSTRAINT ck_courier_history_metadata_object CHECK (metadata IS NULL OR jsonb_typeof(metadata) = 'object');

ALTER TABLE assignment_service.assignments
    ADD CONSTRAINT uq_assignment_delivery_attempt UNIQUE (delivery_id, attempt_number),
    ADD CONSTRAINT uq_assignment_reservation_request UNIQUE (reservation_request_id),
    ADD CONSTRAINT ck_assignment_status CHECK (status IN ('OFFERED', 'ACCEPTED', 'DECLINED', 'EXPIRED', 'COMPLETED', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_assignment_attempt CHECK (attempt_number BETWEEN 1 AND 1000),
    ADD CONSTRAINT ck_assignment_version CHECK (version >= 1),
    ADD CONSTRAINT ck_assignment_timestamps CHECK (expires_at > offered_at AND (responded_at IS NULL OR responded_at >= offered_at) AND (completed_at IS NULL OR completed_at >= offered_at) AND (cancelled_at IS NULL OR cancelled_at >= offered_at) AND updated_at >= created_at),
    ADD CONSTRAINT ck_assignment_acceptance_time CHECK (status <> 'ACCEPTED' OR (responded_at IS NOT NULL AND responded_at <= expires_at)),
    ADD CONSTRAINT ck_assignment_decline_time CHECK (status <> 'DECLINED' OR responded_at IS NOT NULL),
    ADD CONSTRAINT ck_assignment_expiry_time CHECK (status <> 'EXPIRED' OR expires_at <= updated_at),
    ADD CONSTRAINT ck_assignment_completion_time CHECK ((status = 'COMPLETED') = (completed_at IS NOT NULL)),
    ADD CONSTRAINT ck_assignment_cancellation_time CHECK ((status = 'CANCELLED') = (cancelled_at IS NOT NULL)),
    ADD CONSTRAINT ck_assignment_failure_reason CHECK (status NOT IN ('DECLINED', 'FAILED') OR failure_reason_category IS NOT NULL);

ALTER TABLE assignment_service.assignment_history
    ADD CONSTRAINT fk_assignment_history_assignment FOREIGN KEY (aggregate_id) REFERENCES assignment_service.assignments(id),
    ADD CONSTRAINT ck_assignment_history_previous_status CHECK (previous_status IS NULL OR previous_status IN ('OFFERED', 'ACCEPTED', 'DECLINED', 'EXPIRED', 'COMPLETED', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_assignment_history_new_status CHECK (new_status IN ('OFFERED', 'ACCEPTED', 'DECLINED', 'EXPIRED', 'COMPLETED', 'FAILED', 'CANCELLED')),
    ADD CONSTRAINT ck_assignment_history_change CHECK (previous_status IS NULL OR previous_status <> new_status),
    ADD CONSTRAINT ck_assignment_history_metadata_object CHECK (metadata IS NULL OR jsonb_typeof(metadata) = 'object');

ALTER TABLE notification_adapter_service.notification_attempts
    ADD CONSTRAINT uq_notification_source_attempt UNIQUE (source_event_id, channel, attempt_number),
    ADD CONSTRAINT ck_notification_channel CHECK (channel IN ('EMAIL', 'SMS', 'PUSH')),
    ADD CONSTRAINT ck_notification_attempt_number CHECK (attempt_number BETWEEN 1 AND 100),
    ADD CONSTRAINT ck_notification_version CHECK (version >= 1),
    ADD CONSTRAINT ck_notification_timestamps CHECK (updated_at >= created_at AND (delivered_by_provider_at IS NULL OR delivered_by_provider_at >= accepted_by_provider_at) AND (failed_at IS NULL OR failed_at >= created_at) AND (dead_lettered_at IS NULL OR dead_lettered_at >= COALESCE(failed_at, created_at))),
    ADD CONSTRAINT ck_notification_failure_data CHECK (failed_at IS NULL OR failure_code IS NOT NULL);

ALTER TABLE map_adapter_service.map_lookups
    ADD CONSTRAINT uq_map_lookup_request_hash UNIQUE (lookup_type, request_hash),
    ADD CONSTRAINT ck_map_lookup_type CHECK (lookup_type IN ('GEOCODING', 'ROUTE_ESTIMATE')),
    ADD CONSTRAINT ck_map_lookup_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_map_lookup_coordinates CHECK ((latitude IS NULL) = (longitude IS NULL) AND (latitude IS NULL OR latitude BETWEEN -90 AND 90) AND (longitude IS NULL OR longitude BETWEEN -180 AND 180)),
    ADD CONSTRAINT ck_map_lookup_distance CHECK (distance_meters IS NULL OR distance_meters >= 0),
    ADD CONSTRAINT ck_map_lookup_duration CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
    ADD CONSTRAINT ck_map_lookup_result_object CHECK (result_payload IS NULL OR jsonb_typeof(result_payload) = 'object'),
    ADD CONSTRAINT ck_map_lookup_version CHECK (version >= 1),
    ADD CONSTRAINT ck_map_lookup_timestamps CHECK (updated_at >= created_at AND (observed_at IS NULL OR observed_at >= created_at) AND (completed_at IS NULL OR completed_at >= created_at) AND (expires_at IS NULL OR expires_at >= created_at)),
    ADD CONSTRAINT ck_map_lookup_failure_data CHECK (failure_code IS NULL OR retryable IS NOT NULL);

CREATE FUNCTION order_service.reject_immutable_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'immutable row in %.%', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '55000'; END $$;
CREATE FUNCTION payment_service.reject_immutable_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'immutable row in %.%', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '55000'; END $$;
CREATE FUNCTION warehouse_service.reject_immutable_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'immutable row in %.%', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '55000'; END $$;
CREATE FUNCTION delivery_service.reject_immutable_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'immutable row in %.%', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '55000'; END $$;
CREATE FUNCTION courier_service.reject_immutable_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'immutable row in %.%', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '55000'; END $$;
CREATE FUNCTION assignment_service.reject_immutable_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'immutable row in %.%', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '55000'; END $$;

CREATE TRIGGER trg_order_items_immutable BEFORE UPDATE OR DELETE ON order_service.order_items FOR EACH ROW EXECUTE FUNCTION order_service.reject_immutable_mutation();
CREATE TRIGGER trg_order_history_immutable BEFORE UPDATE OR DELETE ON order_service.order_history FOR EACH ROW EXECUTE FUNCTION order_service.reject_immutable_mutation();
CREATE TRIGGER trg_payment_history_immutable BEFORE UPDATE OR DELETE ON payment_service.payment_history FOR EACH ROW EXECUTE FUNCTION payment_service.reject_immutable_mutation();
CREATE TRIGGER trg_preparation_history_immutable BEFORE UPDATE OR DELETE ON warehouse_service.preparation_history FOR EACH ROW EXECUTE FUNCTION warehouse_service.reject_immutable_mutation();
CREATE TRIGGER trg_delivery_history_immutable BEFORE UPDATE OR DELETE ON delivery_service.delivery_history FOR EACH ROW EXECUTE FUNCTION delivery_service.reject_immutable_mutation();
CREATE TRIGGER trg_courier_history_immutable BEFORE UPDATE OR DELETE ON courier_service.courier_history FOR EACH ROW EXECUTE FUNCTION courier_service.reject_immutable_mutation();
CREATE TRIGGER trg_assignment_history_immutable BEFORE UPDATE OR DELETE ON assignment_service.assignment_history FOR EACH ROW EXECUTE FUNCTION assignment_service.reject_immutable_mutation();

COMMIT;
