import type { User } from '../system';
import type { Contact } from './contact';
import type { Organization } from './organization';

export interface Property {
        id?: string;
        status?: string;
        code?: string;
        title?: string;
        description?: string | null;
        business_class?: 'arriendo' | 'venta' | 'ambos';
        type?: 'apto' | 'casa' | 'oficina' | 'lote' | 'finca' | 'otro';
        tenant_id?: string;
        address?: string | null;
        city?: string | null;
        state?: string | null;
        country?: string | null;
        zipcode?: string | null;
        area_m2?: number | null;
        bedrooms?: number | null;
        bathrooms?: number | null;
        parking?: number | null;
        estrato?: number | null;
        rent_price?: number | null;
        sale_price?: number | null;
        available_from?: string | null;
        extras?: Record<string, unknown>;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}

export interface PropertyAmenity {
        id?: string;
        amenity_id?: string;
        property_id?: string | Property;
}

export interface PropertyService {
        id?: string;
        property_id?: string | Property;
        service_kind?: string;
        account_ref?: string | null;
        provider?: string | null;
        notes?: string | null;
}

export interface PropertyDocument {
        id?: string;
        property_id?: string | Property;
        doc_type?: string;
        status?: string;
        file?: string;
        issued_at?: string | null;
        expires_at?: string | null;
        notes?: string | null;
}

export interface Contract {
        id?: string;
        tenant_id?: string;
        type?: string;
        status?: string;
        start_date?: string | null;
        end_date?: string | null;
        auto_renew?: boolean;
        exclusive?: boolean;
        rent_amount?: number | null;
        sale_amount?: number | null;
        admin_fee_pct?: number | null;
        guarantee_pct?: number | null;
        digital_bond_pct?: number | null;
        project_id?: string;
        property_id?: string;
        unit_id?: string | null;
        variables?: Record<string, unknown>;
        extras?: Record<string, unknown>;
}

export interface ContractParty {
        id?: string;
        contract_id?: string | Contract;
        contact_id?: string | Contact | null;
        organization_id?: string | Organization | null;
        role?: string;
        ownership_pct?: number | null;
        notes?: string | null;
}

export interface Partner {
        id?: string;
        tenant_id?: string;
        display_name?: string;
        type?: string;
        contact_id?: string | Contact | null;
        organization_id?: string | Organization | null;
        default_terms?: Record<string, unknown> | null;
        bank_info?: Record<string, unknown> | null;
        extras?: Record<string, unknown> | null;
}

export interface PartnerCommission {
        id?: string;
        partner_id?: string | Partner;
        project_id?: string;
        contract_id?: string | Contract | null;
        role?: string;
        basis?: string;
        percent?: number | null;
        amount?: number | null;
        status?: string;
        due_on?: string | null;
        paid_on?: string | null;
        notes?: string | null;
}

export interface Payout {
        id?: string;
        partner_commission_id?: string | PartnerCommission;
        status?: string;
        scheduled_at?: string | null;
        paid_at?: string | null;
        amount?: number | null;
        method?: string | null;
        notes?: string | null;
}

export interface DynamicForm {
        id?: string;
        name?: string;
        schema?: Record<string, unknown>[];
        target?: string;
        active?: boolean;
}
