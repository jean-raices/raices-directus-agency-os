import type { User } from '../system';
import type { Tenant } from './tenant';
import type { Contact } from './contact';

export interface Property {
        id?: string;
        status?: 'draft' | 'available' | 'rented' | 'sold' | 'inactive' | string | null;
        sort?: number | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
        tenant_id?: (string | Tenant) | null;
        business_class?: 'rent' | 'sale' | 'rent_or_sale' | string | null;
        property_type?: 'apartment' | 'house' | 'office' | 'lot' | string | null;
        name?: string | null;
        address?: string | null;
        geo?: Record<string, any> | null;
        price_rent?: number | null;
        price_sale?: number | null;
        area_total?: number | null;
        bedrooms?: number | null;
        bathrooms?: number | null;
        parking_spaces?: number | null;
        virtual_tour_url?: string | null;
        extras?: Record<string, any> | null;
        owners?: (string | PropertyContact)[];
        units?: (string | PropertyUnit)[];
        documents?: (string | PropertyDocument)[];
        listings?: (string | Listing)[];
}

export interface PropertyUnit {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        property_id?: (string | Property) | null;
        name?: string | null;
        status?: string | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}

export interface PropertyDocument {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        property_id?: (string | Property) | null;
        name?: string | null;
        file?: string | null;
        expiration_date?: string | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}

export interface Listing {
        id?: string;
        tenant_id?: (string | Tenant) | null;
        property_id?: (string | Property) | null;
        portal_name?: 'wasi' | 'fincaraiz' | string | null;
        portal_listing_id?: string | null;
        sync_status?: string | null;
        extras?: Record<string, any> | null;
        user_created?: (string | User) | null;
        date_created?: string | null;
        user_updated?: (string | User) | null;
        date_updated?: string | null;
}

export interface PropertyContact {
        id?: string;
        properties_id?: (string | Property) | null;
        contacts_id?: (string | Contact) | null;
        tenant_id?: (string | Tenant) | null;
        relation_type?: string | null;
        extras?: Record<string, any> | null;
}

export interface PropertyFile {
        id?: string;
        properties_id?: (string | Property) | null;
        directus_files_id?: string | null;
        tenant_id?: (string | Tenant) | null;
}
