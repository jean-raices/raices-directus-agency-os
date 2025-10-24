import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
import { randomUUID } from 'node:crypto';

import pLimit from 'p-limit';
import { createDirectus, rest, authentication, createItems } from '@directus/sdk';
import { z } from 'zod';

const require = createRequire(import.meta.url);
const XLSX = require('xlsx');

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const DEFAULT_OUTPUT_DIR = path.resolve(__dirname, '../..', '..', '.artifacts');

const ZohoContactSchema = z.object({
        zoho_id: z.string(),
        first_name: z.string().optional(),
        last_name: z.string().optional(),
        email: z.string().email().optional(),
        phone: z.string().optional(),
        mobile: z.string().optional(),
        tenant_id: z.string().uuid().optional(),
        roles: z.array(z.string()).optional(),
        extras: z.record(z.any()).optional(),
});

const ZohoPropertySchema = z.object({
        zoho_id: z.string(),
        code: z.string().optional(),
        title: z.string().optional(),
        type: z.string().optional(),
        business_class: z.string().optional(),
        address: z.string().optional(),
        city: z.string().optional(),
        state: z.string().optional(),
        country: z.string().optional(),
        zipcode: z.string().optional(),
        bedrooms: z.coerce.number().optional(),
        bathrooms: z.coerce.number().optional(),
        area_m2: z.coerce.number().optional(),
        rent_price: z.coerce.number().optional(),
        sale_price: z.coerce.number().optional(),
        tenant_id: z.string().uuid().optional(),
        extras: z.record(z.any()).optional(),
});

const ZohoProjectSchema = z.object({
        zoho_id: z.string(),
        name: z.string().optional(),
        kind: z.string().optional(),
        stage_external: z.string().optional(),
        risk_legal: z.string().optional(),
        risk_technical: z.string().optional(),
        risk_commercial: z.string().optional(),
        primary_property_external: z.string().optional(),
        primary_contact_external: z.string().optional(),
        amount: z.coerce.number().optional(),
        probability: z.coerce.number().optional(),
        tenant_id: z.string().uuid().optional(),
        extras: z.record(z.any()).optional(),
});

const ZohoContractSchema = z.object({
        zoho_id: z.string(),
        project_external: z.string().optional(),
        property_external: z.string().optional(),
        type: z.string().optional(),
        status: z.string().optional(),
        start_date: z.string().optional(),
        end_date: z.string().optional(),
        rent_amount: z.coerce.number().optional(),
        sale_amount: z.coerce.number().optional(),
        tenant_id: z.string().uuid().optional(),
        extras: z.record(z.any()).optional(),
});

interface IdMapBucket {
        [zohoId: string]: string;
}

interface ImportContext {
        tenantId: string;
        idMap: Record<string, IdMapBucket>;
        unmatched: Record<string, unknown[]>;
}

const limit = pLimit(4);

function assertEnv(name: string): string {
        const value = process.env[name];
        if (!value) {
                throw new Error(`Missing required environment variable ${name}`);
        }
        return value;
}

function sheetToJson(sheet: any): Record<string, unknown>[] {
        return XLSX.utils.sheet_to_json(sheet, { defval: null });
}

function ensureArray<T>(value: T | T[] | undefined): T[] {
        if (!value) return [];
        return Array.isArray(value) ? value : [value];
}

async function upsertItems<T extends Record<string, any>>(client: any, collection: string, payloads: T[]) {
        if (payloads.length === 0) {
                return [];
        }

        const chunkSize = 25;
        const created: any[] = [];
        for (let i = 0; i < payloads.length; i += chunkSize) {
                const chunk = payloads.slice(i, i + chunkSize);
                const result = await client.request(createItems(collection, chunk));
                created.push(...ensureArray(result));
        }
        return created;
}

async function importContacts(rows: Record<string, unknown>[], ctx: ImportContext, client: any) {
        const mapped = rows.map((row) => {
                const normalizedRoles = ensureArray((row['Roles'] ?? row['roles']) as string | string[] | undefined)
                        .map((role) => role.toLowerCase())
                        .filter(Boolean);

                const parsed = ZohoContactSchema.parse({
                        zoho_id: String(row['Zoho ID'] ?? row['id'] ?? randomUUID()),
                        first_name: (row['First Name'] ?? row['Nombre']) as string | undefined,
                        last_name: (row['Last Name'] ?? row['Apellido']) as string | undefined,
                        email: (row['Email'] ?? row['Correo']) as string | undefined,
                        phone: (row['Phone'] ?? row['Teléfono']) as string | undefined,
                        mobile: (row['Mobile'] ?? row['Celular']) as string | undefined,
                        tenant_id: ctx.tenantId,
                        roles: normalizedRoles,
                        extras: row,
                });

                return {
                        ...parsed,
                        id: randomUUID(),
                };
        });

        const created = await upsertItems(client, 'contacts', mapped);
        created.forEach((item: any, index: number) => {
                ctx.idMap.contacts ??= {};
                ctx.idMap.contacts[mapped[index].zoho_id] = item.id ?? mapped[index].id;
        });
}

async function importProperties(rows: Record<string, unknown>[], ctx: ImportContext, client: any) {
        const mapped = rows.map((row) => {
                const parsed = ZohoPropertySchema.parse({
                        zoho_id: String(row['Zoho ID'] ?? row['id'] ?? randomUUID()),
                        code: (row['Code'] ?? row['Código']) as string | undefined,
                        title: (row['Title'] ?? row['Título']) as string | undefined,
                        type: (row['Type'] ?? row['Tipo']) as string | undefined,
                        business_class: (row['Business Class'] ?? row['Negocio']) as string | undefined,
                        address: (row['Address'] ?? row['Dirección']) as string | undefined,
                        city: (row['City'] ?? row['Ciudad']) as string | undefined,
                        state: (row['State'] ?? row['Estado']) as string | undefined,
                        country: (row['Country'] ?? row['País']) as string | undefined,
                        zipcode: (row['Zipcode'] ?? row['Código Postal']) as string | undefined,
                        bedrooms: row['Bedrooms'] as number | undefined,
                        bathrooms: row['Bathrooms'] as number | undefined,
                        area_m2: row['Area m2'] as number | undefined,
                        rent_price: row['Rent Price'] as number | undefined,
                        sale_price: row['Sale Price'] as number | undefined,
                        tenant_id: ctx.tenantId,
                        extras: row,
                });

                return {
                        ...parsed,
                        id: randomUUID(),
                        status: 'borrador',
                };
        });

        const created = await upsertItems(client, 'properties', mapped);
        created.forEach((item: any, index: number) => {
                ctx.idMap.properties ??= {};
                ctx.idMap.properties[mapped[index].zoho_id] = item.id ?? mapped[index].id;
        });
}

async function importProjects(rows: Record<string, unknown>[], ctx: ImportContext, client: any) {
        const mapped = rows.map((row) => {
                const parsed = ZohoProjectSchema.parse({
                        zoho_id: String(row['Zoho ID'] ?? row['id'] ?? randomUUID()),
                        name: (row['Name'] ?? row['Nombre']) as string | undefined,
                        kind: (row['Kind'] ?? row['Tipo']) as string | undefined,
                        stage_external: (row['Stage'] ?? row['Etapa']) as string | undefined,
                        risk_legal: (row['Risk Legal'] ?? row['Riesgo Legal']) as string | undefined,
                        risk_technical: (row['Risk Technical'] ?? row['Riesgo Técnico']) as string | undefined,
                        risk_commercial: (row['Risk Commercial'] ?? row['Riesgo Comercial']) as string | undefined,
                        primary_property_external: (row['Property'] ?? row['Propiedad']) as string | undefined,
                        primary_contact_external: (row['Primary Contact'] ?? row['Contacto']) as string | undefined,
                        amount: row['Amount'] as number | undefined,
                        probability: row['Probability'] as number | undefined,
                        tenant_id: ctx.tenantId,
                        extras: row,
                });

                const stageId = ctx.idMap.pipeline_stages?.[parsed.stage_external ?? ''];
                const primaryPropertyId = parsed.primary_property_external
                        ? ctx.idMap.properties?.[parsed.primary_property_external]
                        : undefined;
                const primaryContactId = parsed.primary_contact_external
                        ? ctx.idMap.contacts?.[parsed.primary_contact_external]
                        : undefined;

                return {
                        ...parsed,
                        id: randomUUID(),
                        stage_id: stageId,
                        primary_property_id: primaryPropertyId,
                        primary_contact_id: primaryContactId,
                        status: 'open',
                };
        });

        const created = await upsertItems(client, 'projects', mapped);
        created.forEach((item: any, index: number) => {
                ctx.idMap.projects ??= {};
                ctx.idMap.projects[mapped[index].zoho_id] = item.id ?? mapped[index].id;
        });

        const linkPayloads = mapped
                .map((project) => {
                        if (!project.primary_property_id) return null;
                        return {
                                id: randomUUID(),
                                project_id: project.id,
                                property_id: project.primary_property_id,
                                tenant_id: ctx.tenantId,
                                is_primary: true,
                        };
                })
                .filter(Boolean) as Record<string, unknown>[];

        await upsertItems(client, 'deal_properties', linkPayloads);
}

async function importContracts(rows: Record<string, unknown>[], ctx: ImportContext, client: any) {
        const mapped = rows.map((row) => {
                const parsed = ZohoContractSchema.parse({
                        zoho_id: String(row['Zoho ID'] ?? row['id'] ?? randomUUID()),
                        project_external: (row['Project'] ?? row['Proyecto']) as string | undefined,
                        property_external: (row['Property'] ?? row['Propiedad']) as string | undefined,
                        type: (row['Type'] ?? row['Tipo']) as string | undefined,
                        status: (row['Status'] ?? row['Estado']) as string | undefined,
                        start_date: (row['Start Date'] ?? row['Inicio']) as string | undefined,
                        end_date: (row['End Date'] ?? row['Fin']) as string | undefined,
                        rent_amount: row['Rent Amount'] as number | undefined,
                        sale_amount: row['Sale Amount'] as number | undefined,
                        tenant_id: ctx.tenantId,
                        extras: row,
                });

                const projectId = parsed.project_external ? ctx.idMap.projects?.[parsed.project_external] : undefined;
                const propertyId = parsed.property_external ? ctx.idMap.properties?.[parsed.property_external] : undefined;

                return {
                        ...parsed,
                        id: randomUUID(),
                        project_id: projectId,
                        property_id: propertyId,
                };
        });

        const created = await upsertItems(client, 'contracts', mapped);
        created.forEach((item: any, index: number) => {
                ctx.idMap.contracts ??= {};
                ctx.idMap.contracts[mapped[index].zoho_id] = item.id ?? mapped[index].id;
        });
}

async function main() {
        const filePath = process.argv[2];
        if (!filePath) {
                        // eslint-disable-next-line no-console
                console.error('Usage: pnpm import:zoho <path-to-excel> [--tenant <uuid>]');
                process.exit(1);
        }

        const tenantArgIndex = process.argv.findIndex((arg) => arg === '--tenant');
        const tenantId = tenantArgIndex >= 0 ? process.argv[tenantArgIndex + 1] : process.env.RAICES_DEFAULT_TENANT_ID;
        if (!tenantId) {
                throw new Error('Provide --tenant <uuid> or set RAICES_DEFAULT_TENANT_ID');
        }

        const ctx: ImportContext = {
                tenantId,
                idMap: {},
                unmatched: { projects: [], properties: [], contracts: [], contacts: [] },
        };

        const directusUrl = assertEnv('DIRECTUS_URL');
        const directusToken = assertEnv('DIRECTUS_SERVER_TOKEN');

        const client = createDirectus(directusUrl).with(rest()).with(authentication());
        await client.login('static', { token: directusToken });

        const workbook = XLSX.readFile(filePath);
        const contactRows = workbook.Sheets['Contacts'] ? sheetToJson(workbook.Sheets['Contacts']) : [];
        const propertyRows = workbook.Sheets['Properties'] ? sheetToJson(workbook.Sheets['Properties']) : [];
        const projectRows = workbook.Sheets['Opportunities'] ? sheetToJson(workbook.Sheets['Opportunities']) : [];
        const contractRows = workbook.Sheets['Contracts'] ? sheetToJson(workbook.Sheets['Contracts']) : [];

        await mkdir(DEFAULT_OUTPUT_DIR, { recursive: true });

        const tasks = [
                limit(() => importContacts(contactRows, ctx, client)),
                limit(() => importProperties(propertyRows, ctx, client)),
        ];
        await Promise.all(tasks);

        await importProjects(projectRows, ctx, client);
        await importContracts(contractRows, ctx, client);

        const idMapPath = path.join(DEFAULT_OUTPUT_DIR, 'zoho-id-map.json');
        await writeFile(idMapPath, JSON.stringify(ctx.idMap, null, 2));

        const logPath = path.join(DEFAULT_OUTPUT_DIR, 'zoho-unmatched.json');
        await writeFile(logPath, JSON.stringify(ctx.unmatched, null, 2));

                        // eslint-disable-next-line no-console
        console.log(`Import completed. Maps written to ${idMapPath}`);
}

main().catch((error) => {
                        // eslint-disable-next-line no-console
        console.error('Zoho import failed', error);
        process.exit(1);
});
