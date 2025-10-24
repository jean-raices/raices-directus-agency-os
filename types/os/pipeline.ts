import type { User } from '../system';
import type { Tenant } from './tenant';

export interface PipelineDef {
        id?: string;
        status?: string | null;
        sort?: number | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        name?: string | null;
        icon?: string | null;
        color?: string | null;
        kind?: 'captacion' | 'colocacion' | 'servicio' | string | null;
        tenant_id?: (string | Tenant) | null;
        extras?: Record<string, any> | null;
        stages?: (string | PipelineStage)[];
}

export interface PipelineStage {
        id?: string;
        status?: string | null;
        sort?: number | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        name?: string | null;
        color?: string | null;
        pipeline_def_id?: (string | PipelineDef) | null;
        tenant_id?: (string | Tenant) | null;
        extras?: Record<string, any> | null;
}
