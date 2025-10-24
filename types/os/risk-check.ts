import type { User } from '../system';
import type { Tenant } from './tenant';
import type { Contact } from './contact';

export interface RiskCheck {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        contact_id?: (string | Contact) | null;
        provider?: 'transunion' | 'manual' | string | null;
        status?: string | null;
        score?: string | null;
        report_file?: string | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}
