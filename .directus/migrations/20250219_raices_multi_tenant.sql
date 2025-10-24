-- Raíces multi-tenant extension migration
-- This migration is idempotent and adds all Raíces real-estate schema objects
-- required to extend Agency OS without destructive changes.

BEGIN;

-- Ensure extensions for UUID/JSONB helpers and spatial data are available
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS postgis;

-- === PART A: Extend existing Agency OS collections ===

-- Projects (Deals / Opportunities hub)
ALTER TABLE IF EXISTS public.projects
        ADD COLUMN IF NOT EXISTS tenant_id uuid,
        ADD COLUMN IF NOT EXISTS kind text,
        ADD COLUMN IF NOT EXISTS stage_id uuid,
        ADD COLUMN IF NOT EXISTS primary_property_id uuid,
        ADD COLUMN IF NOT EXISTS primary_contact_id uuid,
        ADD COLUMN IF NOT EXISTS amount numeric(14,2),
        ADD COLUMN IF NOT EXISTS currency text,
        ADD COLUMN IF NOT EXISTS probability int,
        ADD COLUMN IF NOT EXISTS opened_at timestamptz,
        ADD COLUMN IF NOT EXISTS closed_at timestamptz,
        ADD COLUMN IF NOT EXISTS status text,
        ADD COLUMN IF NOT EXISTS source text,
        ADD COLUMN IF NOT EXISTS ref_code text,
        ADD COLUMN IF NOT EXISTS risk_legal text,
        ADD COLUMN IF NOT EXISTS risk_technical text,
        ADD COLUMN IF NOT EXISTS risk_commercial text,
        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;

ALTER TABLE IF EXISTS public.projects
        ADD COLUMN IF NOT EXISTS probability_check CHECK (probability BETWEEN 0 AND 100);

CREATE INDEX IF NOT EXISTS projects_tenant_id_idx ON public.projects USING btree (tenant_id);
CREATE INDEX IF NOT EXISTS projects_tenant_kind_idx ON public.projects USING btree (tenant_id, kind);
CREATE INDEX IF NOT EXISTS projects_tenant_status_idx ON public.projects USING btree (tenant_id, status);
CREATE INDEX IF NOT EXISTS projects_stage_idx ON public.projects USING btree (stage_id);
CREATE INDEX IF NOT EXISTS projects_primary_property_idx ON public.projects USING btree (primary_property_id);
CREATE INDEX IF NOT EXISTS projects_primary_contact_idx ON public.projects USING btree (primary_contact_id);
CREATE INDEX IF NOT EXISTS projects_extras_gin_idx ON public.projects USING gin (extras);

-- Contacts and organizations
do $$
BEGIN
        IF to_regclass('public.contacts') IS NOT NULL THEN
                ALTER TABLE public.contacts
                        ADD COLUMN IF NOT EXISTS tenant_id uuid,
                        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb,
                        ADD COLUMN IF NOT EXISTS roles text[] DEFAULT ARRAY[]::text[];
                CREATE INDEX IF NOT EXISTS contacts_tenant_id_idx ON public.contacts USING btree (tenant_id);
                CREATE INDEX IF NOT EXISTS contacts_roles_gin_idx ON public.contacts USING gin (roles);
                CREATE INDEX IF NOT EXISTS contacts_extras_gin_idx ON public.contacts USING gin (extras);
        END IF;
        IF to_regclass('public.organizations') IS NOT NULL THEN
                ALTER TABLE public.organizations
                        ADD COLUMN IF NOT EXISTS tenant_id uuid,
                        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
                CREATE INDEX IF NOT EXISTS organizations_tenant_id_idx ON public.organizations USING btree (tenant_id);
                CREATE INDEX IF NOT EXISTS organizations_extras_gin_idx ON public.organizations USING gin (extras);
        END IF;
        IF to_regclass('public.activities') IS NOT NULL THEN
                ALTER TABLE public.activities
                        ADD COLUMN IF NOT EXISTS tenant_id uuid,
                        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
                CREATE INDEX IF NOT EXISTS activities_tenant_id_idx ON public.activities USING btree (tenant_id);
        END IF;
        IF to_regclass('public.services') IS NOT NULL THEN
                ALTER TABLE public.services
                        ADD COLUMN IF NOT EXISTS tenant_id uuid,
                        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
                CREATE INDEX IF NOT EXISTS services_tenant_id_idx ON public.services USING btree (tenant_id);
        END IF;
        IF to_regclass('public.invoices') IS NOT NULL THEN
                ALTER TABLE public.invoices
                        ADD COLUMN IF NOT EXISTS tenant_id uuid,
                        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
                CREATE INDEX IF NOT EXISTS invoices_tenant_id_idx ON public.invoices USING btree (tenant_id);
        END IF;
        IF to_regclass('public.payments') IS NOT NULL THEN
                ALTER TABLE public.payments
                        ADD COLUMN IF NOT EXISTS tenant_id uuid,
                        ADD COLUMN IF NOT EXISTS extras jsonb DEFAULT '{}'::jsonb;
                CREATE INDEX IF NOT EXISTS payments_tenant_id_idx ON public.payments USING btree (tenant_id);
        END IF;
END$$;

-- === PART B: New real-estate collections ===

CREATE TABLE IF NOT EXISTS public.properties (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        status text NOT NULL DEFAULT 'borrador',
        sort int,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        code text NOT NULL,
        title text NOT NULL,
        description text,
        type text NOT NULL,
        business_class text NOT NULL,
        address text,
        city text,
        state text,
        country text,
        zipcode text,
        geo geometry(Point,4326),
        area_m2 numeric(10,2),
        bedrooms int,
        bathrooms int,
        parking int,
        estrato int,
        rent_price numeric(14,2),
        sale_price numeric(14,2),
        available_from date,
        tour_virtual_url text,
        wasi_code text,
        metrocuadrado_code text,
        fincaraiz_code text,
        proppit_code text,
        business_status text DEFAULT 'borrador'
);

ALTER TABLE public.properties
        ADD CONSTRAINT properties_business_status_chk CHECK (business_status IN ('borrador','publicado','pausado','inactivo'));
ALTER TABLE public.properties
        ADD CONSTRAINT properties_type_chk CHECK (type IN ('apto','casa','oficina','lote','finca','otro'));
ALTER TABLE public.properties
        ADD CONSTRAINT properties_business_class_chk CHECK (business_class IN ('arriendo','venta','ambos'));

CREATE UNIQUE INDEX IF NOT EXISTS properties_tenant_code_key ON public.properties (tenant_id, code);
CREATE INDEX IF NOT EXISTS properties_tenant_id_idx ON public.properties USING btree (tenant_id);
CREATE INDEX IF NOT EXISTS properties_geo_idx ON public.properties USING gist (geo);
CREATE INDEX IF NOT EXISTS properties_extras_gin_idx ON public.properties USING gin (extras);

CREATE TABLE IF NOT EXISTS public.property_units (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        unit_label text NOT NULL,
        floor int,
        area_m2 numeric(10,2),
        bedrooms int,
        bathrooms int,
        rent_price numeric(14,2),
        sale_price numeric(14,2),
        availability text DEFAULT 'disponible',
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS property_units_property_idx ON public.property_units (property_id);
CREATE INDEX IF NOT EXISTS property_units_tenant_idx ON public.property_units (tenant_id);
CREATE INDEX IF NOT EXISTS property_units_extras_gin_idx ON public.property_units USING gin (extras);

CREATE TABLE IF NOT EXISTS public.property_documents (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        unit_id uuid REFERENCES public.property_units(id) ON DELETE CASCADE,
        doc_type text NOT NULL,
        file uuid REFERENCES public.directus_files(id) ON DELETE SET NULL,
        status text NOT NULL DEFAULT 'pendiente',
        issued_at date,
        expires_at date,
        notes text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS property_documents_property_idx ON public.property_documents (property_id);
CREATE INDEX IF NOT EXISTS property_documents_unit_idx ON public.property_documents (unit_id);
CREATE INDEX IF NOT EXISTS property_documents_tenant_idx ON public.property_documents (tenant_id);

CREATE TABLE IF NOT EXISTS public.property_services (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        service_kind text NOT NULL,
        account_ref text,
        provider text,
        notes text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS property_services_property_idx ON public.property_services (property_id);
CREATE INDEX IF NOT EXISTS property_services_tenant_idx ON public.property_services (tenant_id);

CREATE TABLE IF NOT EXISTS public.property_media (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        file uuid REFERENCES public.directus_files(id) ON DELETE SET NULL,
        caption text,
        is_primary boolean DEFAULT false,
        sort int,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS property_media_property_idx ON public.property_media (property_id);
CREATE INDEX IF NOT EXISTS property_media_tenant_idx ON public.property_media (tenant_id);

CREATE TABLE IF NOT EXISTS public.amenities (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        name text NOT NULL,
        category text,
        icon text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS amenities_tenant_idx ON public.amenities (tenant_id);

CREATE TABLE IF NOT EXISTS public.property_amenities (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        amenity_id uuid REFERENCES public.amenities(id) ON DELETE CASCADE,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE UNIQUE INDEX IF NOT EXISTS property_amenities_unique ON public.property_amenities (property_id, amenity_id);
CREATE INDEX IF NOT EXISTS property_amenities_tenant_idx ON public.property_amenities (tenant_id);

CREATE TABLE IF NOT EXISTS public.listings (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        portal text NOT NULL,
        external_code text,
        url text,
        status text NOT NULL DEFAULT 'borrador',
        synced_at timestamptz,
        payload jsonb,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS listings_property_idx ON public.listings (property_id);
CREATE INDEX IF NOT EXISTS listings_tenant_idx ON public.listings (tenant_id);
CREATE INDEX IF NOT EXISTS listings_payload_gin_idx ON public.listings USING gin (payload);

CREATE TABLE IF NOT EXISTS public.deal_properties (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        project_id uuid REFERENCES public.projects(id) ON DELETE CASCADE,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        is_primary boolean DEFAULT false,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE UNIQUE INDEX IF NOT EXISTS deal_properties_unique ON public.deal_properties (project_id, property_id);
CREATE INDEX IF NOT EXISTS deal_properties_tenant_idx ON public.deal_properties (tenant_id);

CREATE TABLE IF NOT EXISTS public.visit_records (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        project_id uuid REFERENCES public.projects(id) ON DELETE SET NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE SET NULL,
        contact_id uuid REFERENCES public.contacts(id) ON DELETE SET NULL,
        scheduled_at timestamptz,
        visited_at timestamptz,
        outcome text DEFAULT 'pendiente',
        notes text,
        recording_file uuid REFERENCES public.directus_files(id) ON DELETE SET NULL,
        ai_summary text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS visit_records_project_idx ON public.visit_records (project_id);
CREATE INDEX IF NOT EXISTS visit_records_property_idx ON public.visit_records (property_id);
CREATE INDEX IF NOT EXISTS visit_records_contact_idx ON public.visit_records (contact_id);
CREATE INDEX IF NOT EXISTS visit_records_tenant_idx ON public.visit_records (tenant_id);

CREATE TABLE IF NOT EXISTS public.risk_checks (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        project_id uuid REFERENCES public.projects(id) ON DELETE SET NULL,
        contact_id uuid REFERENCES public.contacts(id) ON DELETE SET NULL,
        provider text,
        reference text,
        score text,
        result text DEFAULT 'pendiente',
        report_file uuid REFERENCES public.directus_files(id) ON DELETE SET NULL,
        requested_at timestamptz,
        received_at timestamptz,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS risk_checks_project_idx ON public.risk_checks (project_id);
CREATE INDEX IF NOT EXISTS risk_checks_contact_idx ON public.risk_checks (contact_id);
CREATE INDEX IF NOT EXISTS risk_checks_tenant_idx ON public.risk_checks (tenant_id);

CREATE TABLE IF NOT EXISTS public.contracts (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        project_id uuid REFERENCES public.projects(id) ON DELETE SET NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE SET NULL,
        unit_id uuid REFERENCES public.property_units(id) ON DELETE SET NULL,
        type text NOT NULL,
        status text NOT NULL DEFAULT 'borrador',
        start_date date,
        end_date date,
        auto_renew boolean DEFAULT false,
        exclusive boolean DEFAULT false,
        rent_amount numeric(14,2),
        sale_amount numeric(14,2),
        admin_fee_pct numeric(5,2),
        guarantee_pct numeric(5,2),
        digital_bond_pct numeric(5,2),
        variables jsonb NOT NULL DEFAULT '{}'::jsonb,
        signed_at timestamptz,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS contracts_project_idx ON public.contracts (project_id);
CREATE INDEX IF NOT EXISTS contracts_property_idx ON public.contracts (property_id);
CREATE INDEX IF NOT EXISTS contracts_tenant_idx ON public.contracts (tenant_id);
CREATE INDEX IF NOT EXISTS contracts_variables_gin_idx ON public.contracts USING gin (variables);

CREATE TABLE IF NOT EXISTS public.contract_parties (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        contract_id uuid REFERENCES public.contracts(id) ON DELETE CASCADE,
        contact_id uuid REFERENCES public.contacts(id) ON DELETE SET NULL,
        organization_id uuid REFERENCES public.organizations(id) ON DELETE SET NULL,
        role text NOT NULL,
        ownership_pct numeric(5,2),
        notes text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS contract_parties_contract_idx ON public.contract_parties (contract_id);
CREATE INDEX IF NOT EXISTS contract_parties_contact_idx ON public.contract_parties (contact_id);
CREATE INDEX IF NOT EXISTS contract_parties_tenant_idx ON public.contract_parties (tenant_id);

CREATE TABLE IF NOT EXISTS public.partners (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        display_name text NOT NULL,
        type text NOT NULL,
        contact_id uuid REFERENCES public.contacts(id) ON DELETE SET NULL,
        organization_id uuid REFERENCES public.organizations(id) ON DELETE SET NULL,
        default_terms jsonb,
        bank_info jsonb,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS partners_tenant_idx ON public.partners (tenant_id);
CREATE INDEX IF NOT EXISTS partners_type_idx ON public.partners (type);

CREATE TABLE IF NOT EXISTS public.partner_commissions (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        partner_id uuid REFERENCES public.partners(id) ON DELETE SET NULL,
        project_id uuid REFERENCES public.projects(id) ON DELETE SET NULL,
        contract_id uuid REFERENCES public.contracts(id) ON DELETE SET NULL,
        role text NOT NULL,
        basis text NOT NULL,
        percent numeric(6,3),
        amount numeric(14,2),
        cap numeric(14,2),
        status text NOT NULL DEFAULT 'pendiente',
        due_on date,
        paid_on date,
        notes text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS partner_commissions_partner_idx ON public.partner_commissions (partner_id);
CREATE INDEX IF NOT EXISTS partner_commissions_project_idx ON public.partner_commissions (project_id);
CREATE INDEX IF NOT EXISTS partner_commissions_contract_idx ON public.partner_commissions (contract_id);
CREATE INDEX IF NOT EXISTS partner_commissions_tenant_idx ON public.partner_commissions (tenant_id);

CREATE TABLE IF NOT EXISTS public.payouts (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        partner_commission_id uuid REFERENCES public.partner_commissions(id) ON DELETE SET NULL,
        invoice_id uuid REFERENCES public.invoices(id) ON DELETE SET NULL,
        payment_reference text,
        status text NOT NULL DEFAULT 'pendiente',
        scheduled_at timestamptz,
        paid_at timestamptz,
        amount numeric(14,2) NOT NULL,
        method text,
        notes text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS payouts_commission_idx ON public.payouts (partner_commission_id);
CREATE INDEX IF NOT EXISTS payouts_tenant_idx ON public.payouts (tenant_id);

CREATE TABLE IF NOT EXISTS public.forms (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        name text NOT NULL,
        schema jsonb NOT NULL,
        active boolean DEFAULT true,
        target text NOT NULL,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS forms_tenant_idx ON public.forms (tenant_id);
CREATE INDEX IF NOT EXISTS forms_schema_gin_idx ON public.forms USING gin (schema);

CREATE TABLE IF NOT EXISTS public.form_responses (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        form_id uuid REFERENCES public.forms(id) ON DELETE CASCADE,
        project_id uuid REFERENCES public.projects(id) ON DELETE SET NULL,
        property_id uuid REFERENCES public.properties(id) ON DELETE SET NULL,
        contact_id uuid REFERENCES public.contacts(id) ON DELETE SET NULL,
        answers jsonb NOT NULL,
        submitted_at timestamptz NOT NULL DEFAULT now(),
        source text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS form_responses_form_idx ON public.form_responses (form_id);
CREATE INDEX IF NOT EXISTS form_responses_tenant_idx ON public.form_responses (tenant_id);
CREATE INDEX IF NOT EXISTS form_responses_answers_gin_idx ON public.form_responses USING gin (answers);

CREATE TABLE IF NOT EXISTS public.deal_stage_history (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        project_id uuid REFERENCES public.projects(id) ON DELETE CASCADE,
        from_stage_id uuid REFERENCES public.pipeline_stages(id) ON DELETE SET NULL,
        to_stage_id uuid REFERENCES public.pipeline_stages(id) ON DELETE SET NULL,
        changed_at timestamptz NOT NULL DEFAULT now(),
        changed_by uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        notes text,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS deal_stage_history_project_idx ON public.deal_stage_history (project_id);
CREATE INDEX IF NOT EXISTS deal_stage_history_tenant_idx ON public.deal_stage_history (tenant_id);

CREATE TABLE IF NOT EXISTS public.activity_links (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        tenant_id uuid NOT NULL,
        activity_id uuid REFERENCES public.activities(id) ON DELETE CASCADE,
        project_id uuid REFERENCES public.projects(id) ON DELETE CASCADE,
        property_id uuid REFERENCES public.properties(id) ON DELETE CASCADE,
        contact_id uuid REFERENCES public.contacts(id) ON DELETE CASCADE,
        organization_id uuid REFERENCES public.organizations(id) ON DELETE CASCADE,
        extras jsonb NOT NULL DEFAULT '{}'::jsonb,
        user_created uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_created timestamptz DEFAULT now(),
        user_updated uuid REFERENCES public.directus_users(id) ON DELETE SET NULL,
        date_updated timestamptz DEFAULT now(),
        deleted_at timestamptz
);

CREATE INDEX IF NOT EXISTS activity_links_activity_idx ON public.activity_links (activity_id);
CREATE INDEX IF NOT EXISTS activity_links_tenant_idx ON public.activity_links (tenant_id);

-- === PART F: Expression indexes for common extras keys ===

CREATE INDEX IF NOT EXISTS properties_extras_estrato_idx
        ON public.properties ((extras ->> 'estrato'));

CREATE INDEX IF NOT EXISTS projects_extras_origin_idx
        ON public.projects ((extras ->> 'origin'));

COMMIT;
