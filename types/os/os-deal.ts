import type { User } from '../system';
import type { Organization } from './organization';
import type { Contact } from './contact';
import type { OsActivity } from './os-activity';
import type { Tenant } from './tenant';
import type { PipelineDef, PipelineStage } from './pipeline';
import type { Property } from './property';
import type { Contract } from './contract';

export interface OsDeal {
        id?: string;
        status?: 'active' | 'won' | 'lost' | 'on_hold' | string | null;
        sort?: number | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        name?: string | null;
        tenant_id?: (string | Tenant) | null;
        kind?: 'captacion' | 'colocacion' | 'servicio' | string | null;
        source?: 'wasi' | 'fincaraiz' | 'manual' | 'referral' | string | null;
        amount?: number | null;
        currency?: 'COP' | 'USD' | string | null;
        opened_at?: string | null;
        closed_at?: string | null;
        pipeline_def_id?: (string | PipelineDef) | null;
        stage_id?: (string | PipelineStage) | null;
        property_id?: (string | Property) | null;
        contact_id?: (string | Contact) | null;
        assignee_id?: (string | User) | null;
        contract_id?: (string | Contract) | null;
        organization?: (string | Organization) | null;
        extras?: Record<string, any> | null;
        notes?: string | null;
        activities?: (string | OsActivity)[];
        visit_records?: (string | VisitRecord)[];
}

export interface OsDealContact {
        id?: string;
        primary?: boolean | null;
        os_deals_id?: (string | OsDeal) | null;
        contacts_id?: (string | Contact) | null;
        sort?: number | null;
}

export interface VisitRecord {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        deal_id?: (string | OsDeal) | null;
        visit_date?: string | null;
        outcome?: string | null;
        notes?: string | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}
