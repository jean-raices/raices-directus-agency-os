-- Multi-tenant Real Estate SaaS foundation
-- Generated migration to extend Agency OS template for multi-tenant real estate platform

BEGIN;

-- Ensure pgcrypto extension is available for UUID generation
CREATE EXTENSION IF NOT EXISTS pgcrypto;

/* -------------------------------------------------------------------------
 * Section 1: Tenants collection (master list of SaaS customers)
 * ------------------------------------------------------------------------- */
CREATE TABLE IF NOT EXISTS tenants (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    status          text NOT NULL DEFAULT 'trial',
    sort            integer,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now(),
    name            text NOT NULL,
    region          text NOT NULL DEFAULT 'global',
    settings        jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS tenants_status_idx ON tenants(status);
CREATE INDEX IF NOT EXISTS tenants_region_idx ON tenants(region);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'tenants', 'apartment', 'Multi-tenant master list', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'tenants');

INSERT INTO directus_fields (collection, field, special, interface, options, display, display_options,
                             readonly, hidden, sort, width, translations, conditions, required)
SELECT 'tenants', field, special, interface, options, display, display_options,
       readonly, hidden, sort, width, translations, conditions, required
FROM (
    VALUES
        ('id', 'uuid', 'input', '{"type":"uuid"}', 'text-input', '{}', true, false, 1, 'full', '[]', '[]', true),
        ('status', NULL, 'select-dropdown', '{"choices":[{"text":"Active","value":"active"},{"text":"Suspended","value":"suspended"},{"text":"Trial","value":"trial"}]}', NULL, '{}', false, false, 2, 'half', '[]', '[]', true),
        ('name', NULL, 'input', '{}', NULL, '{}', false, false, 3, 'full', '[]', '[]', true),
        ('region', NULL, 'select-dropdown', '{"choices":[{"text":"Colombia","value":"co"},{"text":"Mexico","value":"mx"},{"text":"United States","value":"us"},{"text":"Global","value":"global"}]}', NULL, '{}', false, false, 4, 'half', '[]', '[]', true),
        ('settings', 'json', 'json', '{"template":"{\\n  \"feature_flags\": {},\\n  \"ui\": {}\\n}"}', 'json', '{}', false, false, 5, 'full', '[]', '[]', false)
) AS f(field, special, interface, options, display, display_options, readonly, hidden, sort, width, translations, conditions, required)
WHERE NOT EXISTS (
    SELECT 1
    FROM directus_fields
    WHERE collection = 'tenants' AND field = f.field
);

/* -------------------------------------------------------------------------
 * Section 2: Modify Directus system collections
 * ------------------------------------------------------------------------- */
ALTER TABLE IF EXISTS directus_users
    ADD COLUMN IF NOT EXISTS tenant_id uuid;
ALTER TABLE IF EXISTS directus_users
    ADD CONSTRAINT IF NOT EXISTS directus_users_tenant_id_foreign
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE SET NULL;
CREATE INDEX IF NOT EXISTS directus_users_tenant_idx ON directus_users(tenant_id);

ALTER TABLE IF EXISTS directus_roles
    ADD COLUMN IF NOT EXISTS tenant_id uuid;
ALTER TABLE IF EXISTS directus_roles
    ADD CONSTRAINT IF NOT EXISTS directus_roles_tenant_id_foreign
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE SET NULL;
CREATE INDEX IF NOT EXISTS directus_roles_tenant_idx ON directus_roles(tenant_id);

/* -------------------------------------------------------------------------
 * Section 3: Adapt Agency OS core collections
 * ------------------------------------------------------------------------- */
-- Rename projects collection to deals
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'os_projects')
       AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'deals') THEN
        ALTER TABLE os_projects RENAME TO deals;
    END IF;
END $$;

UPDATE directus_collections
SET collection = 'deals', icon = 'home-modern'
WHERE collection = 'os_projects';

UPDATE directus_fields SET collection = 'deals' WHERE collection = 'os_projects';
UPDATE directus_relations SET many_collection = 'deals' WHERE many_collection = 'os_projects';
UPDATE directus_relations SET one_collection = 'deals' WHERE one_collection = 'os_projects';

ALTER TABLE IF EXISTS os_tasks
    RENAME COLUMN project TO deal;

UPDATE directus_fields SET field = 'deal' WHERE collection = 'os_tasks' AND field = 'project';
UPDATE directus_relations SET many_field = 'deal' WHERE many_collection = 'os_tasks' AND many_field = 'project';

ALTER TABLE IF EXISTS deals
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb,
    ADD COLUMN IF NOT EXISTS kind text,
    ADD COLUMN IF NOT EXISTS status text,
    ADD COLUMN IF NOT EXISTS source text,
    ADD COLUMN IF NOT EXISTS amount bigint,
    ADD COLUMN IF NOT EXISTS currency text,
    ADD COLUMN IF NOT EXISTS opened_at timestamptz,
    ADD COLUMN IF NOT EXISTS closed_at timestamptz,
    ADD COLUMN IF NOT EXISTS pipeline_def_id uuid,
    ADD COLUMN IF NOT EXISTS stage_id uuid,
    ADD COLUMN IF NOT EXISTS property_id uuid,
    ADD COLUMN IF NOT EXISTS contact_id uuid,
    ADD COLUMN IF NOT EXISTS assignee_id uuid,
    ADD COLUMN IF NOT EXISTS contract_id uuid;

ALTER TABLE IF EXISTS deals
    ADD CONSTRAINT IF NOT EXISTS deals_tenant_id_foreign FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS deals_tenant_idx ON deals(tenant_id);
CREATE INDEX IF NOT EXISTS deals_kind_idx ON deals(kind);
CREATE INDEX IF NOT EXISTS deals_status_idx ON deals(status);
CREATE INDEX IF NOT EXISTS deals_stage_idx ON deals(stage_id);
CREATE INDEX IF NOT EXISTS deals_pipeline_idx ON deals(pipeline_def_id);
CREATE INDEX IF NOT EXISTS deals_property_idx ON deals(property_id);
CREATE INDEX IF NOT EXISTS deals_extras_gin_idx ON deals USING GIN (extras);

-- Adapt contacts collection
ALTER TABLE IF EXISTS contacts
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb,
    ADD COLUMN IF NOT EXISTS document_type text,
    ADD COLUMN IF NOT EXISTS document_number text,
    ADD COLUMN IF NOT EXISTS role_tags text[] DEFAULT '{}',
    ADD COLUMN IF NOT EXISTS organization_id uuid;

ALTER TABLE IF EXISTS contacts
    ADD CONSTRAINT IF NOT EXISTS contacts_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE,
    ADD CONSTRAINT IF NOT EXISTS contacts_organization_fk FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE SET NULL;

CREATE UNIQUE INDEX IF NOT EXISTS contacts_document_unique ON contacts(tenant_id, document_number);
CREATE INDEX IF NOT EXISTS contacts_tenant_idx ON contacts(tenant_id);
CREATE INDEX IF NOT EXISTS contacts_extras_gin_idx ON contacts USING GIN (extras);

-- Organizations
ALTER TABLE IF EXISTS organizations
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
ALTER TABLE IF EXISTS organizations
    ADD CONSTRAINT IF NOT EXISTS organizations_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS organizations_tenant_idx ON organizations(tenant_id);

-- Pipelines -> pipeline_defs
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'pipelines')
       AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'pipeline_defs') THEN
        ALTER TABLE pipelines RENAME TO pipeline_defs;
    END IF;
END $$;

UPDATE directus_collections
SET collection = 'pipeline_defs', icon = 'funnel'
WHERE collection = 'pipelines';

UPDATE directus_fields SET collection = 'pipeline_defs' WHERE collection = 'pipelines';
UPDATE directus_relations SET many_collection = 'pipeline_defs' WHERE many_collection = 'pipelines';
UPDATE directus_relations SET one_collection = 'pipeline_defs' WHERE one_collection = 'pipelines';

ALTER TABLE IF EXISTS pipeline_defs
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS kind text,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
ALTER TABLE IF EXISTS pipeline_defs
    ADD CONSTRAINT IF NOT EXISTS pipeline_defs_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS pipeline_defs_tenant_idx ON pipeline_defs(tenant_id);
CREATE INDEX IF NOT EXISTS pipeline_defs_extras_gin_idx ON pipeline_defs USING GIN (extras);

-- Pipeline stages referencing pipeline_defs
ALTER TABLE IF EXISTS pipeline_stages
    ADD COLUMN IF NOT EXISTS pipeline_def_id uuid,
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;

UPDATE directus_relations
SET one_collection = 'pipeline_defs', one_field = 'id'
WHERE many_collection = 'pipeline_stages';

ALTER TABLE IF EXISTS pipeline_stages
    ADD CONSTRAINT IF NOT EXISTS pipeline_stages_pipeline_fk FOREIGN KEY (pipeline_def_id) REFERENCES pipeline_defs(id) ON DELETE CASCADE,
    ADD CONSTRAINT IF NOT EXISTS pipeline_stages_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS pipeline_stages_pipeline_idx ON pipeline_stages(pipeline_def_id);
CREATE INDEX IF NOT EXISTS pipeline_stages_tenant_idx ON pipeline_stages(tenant_id);

-- Services
ALTER TABLE IF EXISTS services
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
ALTER TABLE IF EXISTS services
    ADD CONSTRAINT IF NOT EXISTS services_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS services_tenant_idx ON services(tenant_id);

-- Activities
ALTER TABLE IF EXISTS activities
    ADD COLUMN IF NOT EXISTS tenant_id uuid,
    ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
ALTER TABLE IF EXISTS activities
    ADD CONSTRAINT IF NOT EXISTS activities_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS activities_tenant_idx ON activities(tenant_id);

-- Billing engine tables
ALTER TABLE IF EXISTS invoices
    ADD COLUMN IF NOT EXISTS tenant_id uuid;
ALTER TABLE IF EXISTS invoices
    ADD CONSTRAINT IF NOT EXISTS invoices_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS invoices_tenant_idx ON invoices(tenant_id);

ALTER TABLE IF EXISTS invoice_items
    ADD COLUMN IF NOT EXISTS tenant_id uuid;
ALTER TABLE IF EXISTS invoice_items
    ADD CONSTRAINT IF NOT EXISTS invoice_items_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS invoice_items_tenant_idx ON invoice_items(tenant_id);

ALTER TABLE IF EXISTS payments
    ADD COLUMN IF NOT EXISTS tenant_id uuid;
ALTER TABLE IF EXISTS payments
    ADD CONSTRAINT IF NOT EXISTS payments_tenant_fk FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS payments_tenant_idx ON payments(tenant_id);

/* -------------------------------------------------------------------------
 * Section 4: New Real Estate collections
 * ------------------------------------------------------------------------- */
CREATE TABLE IF NOT EXISTS properties (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    status          text NOT NULL DEFAULT 'draft',
    sort            integer,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    business_class  text NOT NULL DEFAULT 'rent',
    property_type   text NOT NULL DEFAULT 'apartment',
    name            text NOT NULL,
    address         text,
    geo             jsonb,
    price_rent      bigint,
    price_sale      bigint,
    area_total      double precision,
    bedrooms        integer,
    bathrooms       integer,
    parking_spaces  integer,
    virtual_tour_url text,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS properties_tenant_idx ON properties(tenant_id);
CREATE INDEX IF NOT EXISTS properties_status_idx ON properties(status);
CREATE INDEX IF NOT EXISTS properties_extras_gin_idx ON properties USING GIN (extras);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'properties', 'home-modern', 'Physical assets', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'properties');

CREATE TABLE IF NOT EXISTS property_units (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id   uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    property_id uuid NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    name        text NOT NULL,
    status      text NOT NULL DEFAULT 'draft',
    extras      jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created timestamptz DEFAULT now(),
    user_updated uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS property_units_property_idx ON property_units(property_id);
CREATE INDEX IF NOT EXISTS property_units_tenant_idx ON property_units(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'property_units', 'building-storey', 'Sub-units for multi-property assets', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'property_units');

CREATE TABLE IF NOT EXISTS property_documents (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    property_id     uuid NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    name            text NOT NULL,
    file            uuid REFERENCES directus_files(id) ON DELETE SET NULL,
    expiration_date date,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS property_documents_property_idx ON property_documents(property_id);
CREATE INDEX IF NOT EXISTS property_documents_tenant_idx ON property_documents(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'property_documents', 'document-duplicate', 'Legal and technical property files', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'property_documents');

CREATE TABLE IF NOT EXISTS listings (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    property_id     uuid NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    portal_name     text NOT NULL,
    portal_listing_id text,
    sync_status     text NOT NULL DEFAULT 'draft',
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS listings_property_idx ON listings(property_id);
CREATE INDEX IF NOT EXISTS listings_tenant_idx ON listings(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'listings', 'cloud-arrow-up', 'Portal synchronization ledger', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'listings');

CREATE TABLE IF NOT EXISTS partners (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name            text NOT NULL,
    type            text NOT NULL DEFAULT 'referrer',
    contact_info    jsonb NOT NULL DEFAULT '{}'::jsonb,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    status          text,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS partners_tenant_idx ON partners(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'partners', 'users', 'Commission partners and referrers', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'partners');

CREATE TABLE IF NOT EXISTS risk_checks (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    contact_id      uuid NOT NULL REFERENCES contacts(id) ON DELETE CASCADE,
    provider        text NOT NULL DEFAULT 'manual',
    status          text NOT NULL DEFAULT 'pending',
    score           text,
    report_file     uuid REFERENCES directus_files(id) ON DELETE SET NULL,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS risk_checks_contact_idx ON risk_checks(contact_id);
CREATE INDEX IF NOT EXISTS risk_checks_tenant_idx ON risk_checks(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'risk_checks', 'shield-half', 'KYC/Sarlaft screening results', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'risk_checks');

CREATE TABLE IF NOT EXISTS visit_records (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    deal_id         uuid NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
    visit_date      timestamptz NOT NULL,
    outcome         text,
    notes           text,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS visit_records_deal_idx ON visit_records(deal_id);
CREATE INDEX IF NOT EXISTS visit_records_tenant_idx ON visit_records(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'visit_records', 'calendar-days', 'Site visit outcomes', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'visit_records');

CREATE TABLE IF NOT EXISTS contracts (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    deal_id         uuid UNIQUE REFERENCES deals(id) ON DELETE SET NULL,
    property_id     uuid REFERENCES properties(id) ON DELETE SET NULL,
    type            text NOT NULL,
    status          text,
    start_date      date,
    end_date        date,
    amount          bigint,
    currency        text,
    variables       jsonb NOT NULL DEFAULT '{}'::jsonb,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS contracts_tenant_idx ON contracts(tenant_id);
CREATE INDEX IF NOT EXISTS contracts_property_idx ON contracts(property_id);
CREATE INDEX IF NOT EXISTS contracts_extras_gin_idx ON contracts USING GIN (extras);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'contracts', 'document-text', 'Executed agreements', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'contracts');

CREATE TABLE IF NOT EXISTS contract_parties (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    contract_id     uuid NOT NULL REFERENCES contracts(id) ON DELETE CASCADE,
    contact_id      uuid NOT NULL REFERENCES contacts(id) ON DELETE CASCADE,
    role            text NOT NULL,
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS contract_parties_contract_idx ON contract_parties(contract_id);
CREATE INDEX IF NOT EXISTS contract_parties_contact_idx ON contract_parties(contact_id);
CREATE INDEX IF NOT EXISTS contract_parties_tenant_idx ON contract_parties(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'contract_parties', 'user-group', 'Contract party roles', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'contract_parties');

CREATE TABLE IF NOT EXISTS payouts (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    partner_commission_id uuid,
    amount          bigint NOT NULL,
    status          text NOT NULL DEFAULT 'pending',
    payee_type      text,
    payee_id        text,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS payouts_tenant_idx ON payouts(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'payouts', 'currency-dollar', 'Outgoing payouts ledger', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'payouts');

CREATE TABLE IF NOT EXISTS partner_commissions (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    partner_id      uuid NOT NULL REFERENCES partners(id) ON DELETE CASCADE,
    deal_id         uuid REFERENCES deals(id) ON DELETE SET NULL,
    amount          bigint NOT NULL,
    status          text NOT NULL DEFAULT 'pending',
    calculation_basis jsonb NOT NULL DEFAULT '{}'::jsonb,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb,
    user_created    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_created    timestamptz DEFAULT now(),
    user_updated    uuid REFERENCES directus_users(id) ON DELETE SET NULL,
    date_updated    timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS partner_commissions_partner_idx ON partner_commissions(partner_id);
CREATE INDEX IF NOT EXISTS partner_commissions_deal_idx ON partner_commissions(deal_id);
CREATE INDEX IF NOT EXISTS partner_commissions_tenant_idx ON partner_commissions(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'partner_commissions', 'scale', 'Partner commission ledger', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'partner_commissions');

-- Many-to-Many support tables
CREATE TABLE IF NOT EXISTS properties_contacts (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    properties_id   uuid NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    contacts_id     uuid NOT NULL REFERENCES contacts(id) ON DELETE CASCADE,
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    relation_type   text,
    extras          jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS properties_contacts_property_idx ON properties_contacts(properties_id);
CREATE INDEX IF NOT EXISTS properties_contacts_contact_idx ON properties_contacts(contacts_id);
CREATE INDEX IF NOT EXISTS properties_contacts_tenant_idx ON properties_contacts(tenant_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'properties_contacts', 'home-person', 'Owner / tenant property links', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'properties_contacts');

CREATE TABLE IF NOT EXISTS properties_files (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    properties_id   uuid NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    directus_files_id uuid NOT NULL REFERENCES directus_files(id) ON DELETE CASCADE,
    tenant_id       uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS properties_files_property_idx ON properties_files(properties_id);
CREATE INDEX IF NOT EXISTS properties_files_file_idx ON properties_files(directus_files_id);

INSERT INTO directus_collections (collection, icon, note, hidden, singleton, translations)
SELECT 'properties_files', 'photo', 'Property media gallery', false, false, '[]'
WHERE NOT EXISTS (SELECT 1 FROM directus_collections WHERE collection = 'properties_files');

-- Reinforce relationships now that supporting tables exist
ALTER TABLE IF EXISTS deals
    ADD CONSTRAINT IF NOT EXISTS deals_pipeline_def_fk FOREIGN KEY (pipeline_def_id) REFERENCES pipeline_defs(id) ON DELETE SET NULL,
    ADD CONSTRAINT IF NOT EXISTS deals_stage_fk FOREIGN KEY (stage_id) REFERENCES pipeline_stages(id) ON DELETE SET NULL,
    ADD CONSTRAINT IF NOT EXISTS deals_contact_fk FOREIGN KEY (contact_id) REFERENCES contacts(id) ON DELETE SET NULL,
    ADD CONSTRAINT IF NOT EXISTS deals_assignee_fk FOREIGN KEY (assignee_id) REFERENCES directus_users(id) ON DELETE SET NULL,
    ADD CONSTRAINT IF NOT EXISTS deals_property_fk FOREIGN KEY (property_id) REFERENCES properties(id) ON DELETE SET NULL,
    ADD CONSTRAINT IF NOT EXISTS deals_contract_fk FOREIGN KEY (contract_id) REFERENCES contracts(id) ON DELETE SET NULL;

ALTER TABLE IF EXISTS payouts
    ADD CONSTRAINT IF NOT EXISTS payouts_partner_commission_fk FOREIGN KEY (partner_commission_id) REFERENCES partner_commissions(id) ON DELETE SET NULL;

/* -------------------------------------------------------------------------
 * Section 5: Relationships adjustments (Foreign keys already declared)
 * ------------------------------------------------------------------------- */
-- Ensure deals.contract_id references contracts
ALTER TABLE IF EXISTS deals
    ADD CONSTRAINT IF NOT EXISTS deals_contract_unique UNIQUE (contract_id);

-- Ensure contracts.deal_id references deals
ALTER TABLE IF EXISTS contracts
    ADD CONSTRAINT IF NOT EXISTS contracts_deal_fk FOREIGN KEY (deal_id) REFERENCES deals(id) ON DELETE SET NULL;

/* -------------------------------------------------------------------------
 * Section 6: Access Policies enforcing tenant isolation
 * ------------------------------------------------------------------------- */

-- Helper function to generate tenant filtered permission rules
CREATE OR REPLACE FUNCTION directus_create_tenant_permission(policy_id uuid, collection_name text)
RETURNS void AS $$
BEGIN
    INSERT INTO directus_permissions (id, policy, collection, action, permissions, validation, presets)
    SELECT gen_random_uuid(), policy_id, collection_name, action,
           jsonb_build_object('_and', jsonb_build_array(jsonb_build_object('tenant_id', jsonb_build_object('_eq', '$CURRENT_USER.tenant_id')))),
           jsonb_build_object('_and', jsonb_build_array(jsonb_build_object('tenant_id', jsonb_build_object('_eq', '$CURRENT_USER.tenant_id')))),
           CASE WHEN action IN ('create') THEN jsonb_build_object('tenant_id', '$CURRENT_USER.tenant_id') ELSE '{}'::jsonb END
    FROM (VALUES ('create'), ('read'), ('update'), ('delete')) AS actions(action)
    WHERE NOT EXISTS (
        SELECT 1 FROM directus_permissions
        WHERE policy = policy_id AND collection = collection_name AND action = actions.action
    );
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE
    policy_id uuid;
BEGIN
    SELECT id INTO policy_id FROM directus_policies WHERE name = 'Tenant Data Isolation';
    IF policy_id IS NULL THEN
        INSERT INTO directus_policies (id, name, icon, description, status) VALUES
            (gen_random_uuid(), 'Tenant Data Isolation', 'shield-check', 'Restrict tenant data access based on tenant_id', 'active')
        RETURNING id INTO policy_id;
    END IF;

    -- Link all non-admin roles to the policy
    INSERT INTO directus_access (id, role, policy)
    SELECT gen_random_uuid(), r.id, policy_id
    FROM directus_roles r
    WHERE r.admin_access = false
      AND NOT EXISTS (
            SELECT 1 FROM directus_access a
            WHERE a.role = r.id AND a.policy = policy_id
        );

    -- Permissions for key collections enforcing tenant filter
    PERFORM directus_create_tenant_permission(policy_id, 'deals');
    PERFORM directus_create_tenant_permission(policy_id, 'contacts');
    PERFORM directus_create_tenant_permission(policy_id, 'organizations');
    PERFORM directus_create_tenant_permission(policy_id, 'properties');
    PERFORM directus_create_tenant_permission(policy_id, 'contracts');
    PERFORM directus_create_tenant_permission(policy_id, 'partners');
    PERFORM directus_create_tenant_permission(policy_id, 'partner_commissions');
    PERFORM directus_create_tenant_permission(policy_id, 'payouts');
    PERFORM directus_create_tenant_permission(policy_id, 'risk_checks');
    PERFORM directus_create_tenant_permission(policy_id, 'visit_records');
    PERFORM directus_create_tenant_permission(policy_id, 'activities');
    PERFORM directus_create_tenant_permission(policy_id, 'invoices');
    PERFORM directus_create_tenant_permission(policy_id, 'invoice_items');
    PERFORM directus_create_tenant_permission(policy_id, 'payments');
    PERFORM directus_create_tenant_permission(policy_id, 'pipeline_defs');
    PERFORM directus_create_tenant_permission(policy_id, 'pipeline_stages');
    PERFORM directus_create_tenant_permission(policy_id, 'services');
    PERFORM directus_create_tenant_permission(policy_id, 'property_units');
    PERFORM directus_create_tenant_permission(policy_id, 'property_documents');
    PERFORM directus_create_tenant_permission(policy_id, 'listings');
    PERFORM directus_create_tenant_permission(policy_id, 'contract_parties');
    PERFORM directus_create_tenant_permission(policy_id, 'properties_contacts');
    PERFORM directus_create_tenant_permission(policy_id, 'properties_files');
END;
$$;

/* -------------------------------------------------------------------------
 * Section 7: Interface configuration (dependent dropdowns for deals)
 * ------------------------------------------------------------------------- */
UPDATE directus_fields
SET options = jsonb_set(
        COALESCE(options, '{}'::jsonb),
        '{filters}',
        jsonb_build_object('kind', jsonb_build_object('_eq', '{{kind}}')),
        true
    )
WHERE collection = 'deals' AND field = 'pipeline_def_id';

UPDATE directus_fields
SET options = jsonb_set(
        COALESCE(options, '{}'::jsonb),
        '{filters}',
        jsonb_build_object('pipeline_def_id', jsonb_build_object('_eq', '{{pipeline_def_id}}')),
        true
    )
WHERE collection = 'deals' AND field = 'stage_id';

/* -------------------------------------------------------------------------
 * Section 8: Initial seeding for default tenant pipelines
 * ------------------------------------------------------------------------- */
WITH default_tenant AS (
    SELECT id FROM tenants ORDER BY date_created LIMIT 1
), inserted_pipeline AS (
    INSERT INTO pipeline_defs (id, tenant_id, name, kind, status)
    SELECT gen_random_uuid(), dt.id, 'Placement - Rent', 'colocacion', 'published'
    FROM default_tenant dt
    WHERE NOT EXISTS (
        SELECT 1 FROM pipeline_defs WHERE name = 'Placement - Rent'
    )
    RETURNING id, tenant_id
)
INSERT INTO pipeline_stages (id, pipeline_def_id, tenant_id, name, sort, status)
SELECT gen_random_uuid(), p.id, p.tenant_id, stage_name, row_number() OVER (), 'published'
FROM inserted_pipeline p,
LATERAL (VALUES
    ('Lead Nuevo'),
    ('Calificación IA'),
    ('Pre-validado Ingresos'),
    ('Tour Virtual Realizado'),
    ('Visita Presencial Agendada'),
    ('Estudio de Documentos (KYC)'),
    ('Negociación'),
    ('Formalización y Contrato'),
    ('Entregado')
) AS stages(stage_name)
WHERE NOT EXISTS (
    SELECT 1 FROM pipeline_stages ps
    JOIN pipeline_defs pd ON ps.pipeline_def_id = pd.id
    WHERE pd.name = 'Placement - Rent'
);

COMMIT;
