import type { User } from '../system';

export interface Tenant {
        id?: string;
        status?: 'active' | 'suspended' | 'trial';
        sort?: number | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        name?: string;
        region?: 'co' | 'mx' | 'us' | 'global';
        settings?: Record<string, any> | null;
}
