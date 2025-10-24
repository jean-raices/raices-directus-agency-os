<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';

const { data: contracts, pending, error } = await useAsyncData(
        'portal-contracts',
        () =>
                useDirectus(
                        readItems('contracts', {
                                fields: [
                                        'id',
                                        'type',
                                        'status',
                                        'start_date',
                                        'end_date',
                                        'rent_amount',
                                        'sale_amount',
                                        {
                                                project_id: ['id', 'name'],
                                        },
                                ],
                                sort: ['-start_date'],
                        }),
                ),
);
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Contratos"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Contracts' },
                        ]"
                />
                <UCard class="mt-6">
                        <template #header>
                                <div class="flex items-center justify-between">
                                        <p class="text-sm text-gray-500">{{ contracts?.length ?? 0 }} contratos activos</p>
                                </div>
                        </template>
                        <VAlert v-if="error" type="error">{{ error.message }}</VAlert>
                        <UTable
                                v-else
                                :rows="contracts ?? []"
                                :loading="pending"
                                :columns="[
                                        { key: 'type', label: 'Tipo' },
                                        { key: 'project', label: 'Negocio' },
                                        { key: 'status', label: 'Estado' },
                                        { key: 'start_date', label: 'Inicio' },
                                        { key: 'end_date', label: 'Fin' },
                                        { key: 'rent_amount', label: 'Canon' },
                                        { key: 'sale_amount', label: 'Venta' },
                                        { key: 'actions', label: '' },
                                ]"
                        >
                                <template #type-data="{ row }">
                                        <NuxtLink :to="`/portal/contracts/${row.id}`" class="capitalize text-primary-600">{{ row.type }}</NuxtLink>
                                </template>
                                <template #project-data="{ row }">
                                        <NuxtLink v-if="row.project_id" :to="`/portal/deals/${row.project_id.id}`" class="text-primary-600">
                                                {{ row.project_id.name }}
                                        </NuxtLink>
                                        <span v-else class="text-gray-400">N/A</span>
                                </template>
                                <template #status-data="{ row }">
                                        <UBadge variant="soft" size="xs" class="uppercase">{{ row.status }}</UBadge>
                                </template>
                                <template #rent_amount-data="{ row }">
                                        {{ row.rent_amount ? formatCurrency(row.rent_amount) : '—' }}
                                </template>
                                <template #sale_amount-data="{ row }">
                                        {{ row.sale_amount ? formatCurrency(row.sale_amount) : '—' }}
                                </template>
                                <template #actions-data="{ row }">
                                        <UButton :to="`/portal/contracts/${row.id}`" size="sm" variant="ghost" icon="i-heroicons-arrow-right" />
                                </template>
                        </UTable>
                </UCard>
        </div>
</template>
