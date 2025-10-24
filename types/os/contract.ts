import type { User } from '../system';
import type { Tenant } from './tenant';
import type { Property } from './property';
import type { OsDeal } from './os-deal';
import type { Contact } from './contact';
import type { OsInvoice } from './os-invoice';

export interface Contract {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        deal_id?: (string | OsDeal) | null;
        property_id?: (string | Property) | null;
        type?: 'mandate' | 'lease' | 'sale' | string | null;
        status?: string | null;
        start_date?: string | null;
        end_date?: string | null;
        amount?: number | null;
        currency?: 'COP' | 'USD' | string | null;
        variables?: Record<string, any> | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        invoices?: (string | OsInvoice)[];
        parties?: (string | ContractParty)[];
}

export interface ContractParty {
        id?: string;
        contract_id?: (string | Contract) | null;
        contact_id?: (string | Contact) | null;
        role?: 'owner' | 'tenant' | 'guarantor' | 'buyer' | string | null;
        tenant_id?: (string | Tenant) | null;
}
