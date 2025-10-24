<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';
const { data: properties, pending, error } = await useAsyncData(
        'portal-properties',
        () =>
                useDirectus(
                        readItems('properties', {
                                fields: [
                                        'id',
                                        'code',
                                        'title',
                                        'status',
                                        'business_class',
                                        'city',
                                        'rent_price',
                                        'sale_price',
                                        'available_from',
                                ],
                                sort: ['title'],
                        }),
                ),
);
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Propiedades"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Properties' },
                        ]"
                />
                <UCard class="mt-6">
                        <template #header>
                                <div class="flex items-center justify-between gap-3">
                                        <p class="text-sm text-gray-500">{{ properties?.length ?? 0 }} propiedades activas</p>
                                </div>
                        </template>
                        <VAlert v-if="error" type="error">{{ error.message }}</VAlert>
                        <UTable
                                v-else
                                :rows="properties ?? []"
                                :loading="pending"
                                :columns="[
                                        { key: 'title', label: 'Título' },
                                        { key: 'code', label: 'Código' },
                                        { key: 'status', label: 'Estado' },
                                        { key: 'business_class', label: 'Negocio' },
                                        { key: 'city', label: 'Ciudad' },
                                        { key: 'rent_price', label: 'Arriendo' },
                                        { key: 'sale_price', label: 'Venta' },
                                        { key: 'available_from', label: 'Disponible' },
                                        { key: 'actions', label: '' },
                                ]"
                        >
                                <template #title-data="{ row }">
                                        <NuxtLink :to="`/portal/properties/${row.id}`" class="font-semibold text-primary-600">{{ row.title }}</NuxtLink>
                                </template>
                                <template #status-data="{ row }">
                                        <UBadge variant="soft" size="xs" class="uppercase">{{ row.status }}</UBadge>
                                </template>
                                <template #business_class-data="{ row }">
                                        <span class="capitalize">{{ row.business_class }}</span>
                                </template>
                                <template #rent_price-data="{ row }">
                                        {{ row.rent_price ? formatCurrency(row.rent_price) : '—' }}
                                </template>
                                <template #sale_price-data="{ row }">
                                        {{ row.sale_price ? formatCurrency(row.sale_price) : '—' }}
                                </template>
                                <template #actions-data="{ row }">
                                        <UButton :to="`/portal/properties/${row.id}`" size="sm" variant="ghost" icon="i-heroicons-arrow-right" />
                                </template>
                        </UTable>
                </UCard>
        </div>
</template>
