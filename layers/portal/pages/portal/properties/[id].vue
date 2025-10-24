<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';

const route = useRoute();
const propertyId = route.params.id as string;

const { data: deals } = await useAsyncData(
        `property-deals-${propertyId}`,
        () =>
                useDirectus(
                        readItems('projects', {
                                fields: ['id', 'name', 'kind', 'status', 'amount', 'currency', 'stage_id'],
                                filter: {
                                        _or: [
                                                { primary_property_id: { _eq: propertyId } },
                                                {
                                                        deal_properties: {
                                                                property_id: { _eq: propertyId },
                                                        },
                                                },
                                        ],
                                },
                                sort: ['-opened_at'],
                        }),
                ),
);

const { data: listings } = await useAsyncData(
        `property-listings-${propertyId}`,
        () =>
                useDirectus(
                        readItems('listings', {
                                fields: ['id', 'portal', 'url', 'status', 'synced_at'],
                                filter: { property_id: { _eq: propertyId } },
                        }),
                ),
);
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Propiedad"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Properties', href: '/portal/properties' },
                                { title: propertyId },
                        ]"
                />

                <div class="space-y-6 mt-6">
                        <UCard>
                                <PropertySummary :property-id="propertyId" />
                        </UCard>
                        <UCard>
                                <template #header>
                                        <TypographyTitle class="text-xl">Deals Relacionados</TypographyTitle>
                                </template>
                                <UTable
                                        :rows="deals ?? []"
                                        :columns="[
                                                { key: 'name', label: 'Nombre' },
                                                { key: 'kind', label: 'Tipo' },
                                                { key: 'status', label: 'Estado' },
                                                { key: 'amount', label: 'Monto' },
                                                { key: 'actions', label: '' },
                                        ]"
                                >
                                        <template #name-data="{ row }">
                                                <NuxtLink :to="`/portal/deals/${row.id}`" class="text-primary-600">{{ row.name }}</NuxtLink>
                                        </template>
                                        <template #kind-data="{ row }">
                                                <span class="capitalize">{{ row.kind }}</span>
                                        </template>
                                        <template #status-data="{ row }">
                                                <UBadge variant="soft" size="xs" class="uppercase">{{ row.status }}</UBadge>
                                        </template>
                                        <template #amount-data="{ row }">
                                                {{
                                                        row.amount
                                                                ? formatCurrency(row.amount, {
                                                                          currency: row.currency ?? 'USD',
                                                                          locale: 'es-CO',
                                                                  })
                                                                : 'N/D'
                                                }}
                                        </template>
                                        <template #actions-data="{ row }">
                                                <UButton :to="`/portal/deals/${row.id}`" size="sm" variant="ghost" icon="i-heroicons-arrow-right" />
                                        </template>
                                </UTable>
                                <p v-if="!deals?.length" class="text-xs text-gray-500">No hay negocios relacionados.</p>
                        </UCard>
                        <UCard>
                                <template #header>
                                        <TypographyTitle class="text-xl">Publicaciones</TypographyTitle>
                                </template>
                                <UTable
                                        :rows="listings ?? []"
                                        :columns="[
                                                { key: 'portal', label: 'Portal' },
                                                { key: 'status', label: 'Estado' },
                                                { key: 'synced_at', label: 'Última sincronización' },
                                                { key: 'url', label: 'Enlace' },
                                        ]"
                                >
                                        <template #status-data="{ row }">
                                                <UBadge variant="soft" size="xs" class="uppercase">{{ row.status }}</UBadge>
                                        </template>
                                        <template #url-data="{ row }">
                                                <NuxtLink v-if="row.url" :href="row.url" target="_blank" class="text-primary-600">Ver publicación</NuxtLink>
                                                <span v-else class="text-gray-400">N/A</span>
                                        </template>
                                </UTable>
                                <p v-if="!listings?.length" class="text-xs text-gray-500">No hay publicaciones.</p>
                        </UCard>
                </div>
        </div>
</template>
