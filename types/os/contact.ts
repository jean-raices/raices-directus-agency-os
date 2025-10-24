import type { User } from '../system';
import type { Organization, OrganizationContact, OsDealContact, OsActivityContact, Tenant, RiskCheck } from '../os';

export interface Contact {
        id?: string;
        /** Is this an active contact? */
        status?: string | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        first_name?: string | null;
        last_name?: string | null;
        user?: (string | User) | null;
        email?: string | null;
        phone?: string | null;
        job_title?: string | null;
        contact_notes?: string | null;
        organizations?: (string | OrganizationContact)[];
        os_deals?: (string | OsDealContact)[];
        activity?: string;
        activities?: (string | OsActivityContact)[];
        tenant_id?: (string | Tenant) | null;
        extras?: Record<string, any> | null;
        document_type?: 'cc' | 'nit' | 'ce' | 'passport' | string | null;
        document_number?: string | null;
        role_tags?: string[] | null;
        organization?: (string | Organization) | null;
        risk_checks?: (string | RiskCheck)[];
}
