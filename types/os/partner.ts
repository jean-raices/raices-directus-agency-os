import type { User } from '../system';
import type { Tenant } from './tenant';
import type { OsDeal } from './os-deal';

export interface Partner {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        name?: string | null;
        type?: 'referrer' | 'external_agent' | string | null;
        contact_info?: Record<string, any> | null;
        extras?: Record<string, any> | null;
        status?: string | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        commissions?: (string | PartnerCommission)[];
}

export interface PartnerCommission {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        partner_id?: (string | Partner) | null;
        deal_id?: (string | OsDeal) | null;
        amount?: number | null;
        status?: 'pending' | 'paid' | string | null;
        calculation_basis?: Record<string, any> | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        payouts?: (string | Payout)[];
}

export interface Payout {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        partner_commission_id?: (string | PartnerCommission) | null;
        amount?: number | null;
        status?: 'pending' | 'paid' | string | null;
        payee_type?: string | null;
        payee_id?: string | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}
