<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';

export interface PartnerCommissionsTableProps {
        partnerId?: string;
        projectId?: string;
        status?: string;
}

const props = defineProps<PartnerCommissionsTableProps>();

const {
        data: commissions,
        pending,
        error,
        refresh,
} = await useAsyncData(
        `partner-commissions-${props.partnerId ?? 'all'}-${props.projectId ?? 'all'}-${props.status ?? 'all'}`,
        () => {
                const filters: Record<string, unknown>[] = [];
                if (props.partnerId) {
                        filters.push({ partner_id: { _eq: props.partnerId } });
                }
                if (props.projectId) {
                        filters.push({ project_id: { _eq: props.projectId } });
                }
                if (props.status) {
                        filters.push({ status: { _eq: props.status } });
                }

                return useDirectus(
                        readItems('partner_commissions', {
                                fields: [
                                        'id',
                                        'role',
                                        'basis',
                                        'percent',
                                        'amount',
                                        'status',
                                        'due_on',
                                        'paid_on',
                                        'notes',
                                        {
                                                partner_id: ['id', 'display_name', 'type'],
                                        },
                                        {
                                                project_id: ['id', 'name', 'kind'],
                                        },
                                ],
                                filter: filters.length ? { _and: filters } : undefined,
                                sort: ['due_on', '-date_created'],
                        }),
                );
        },
        {
                watch: [() => props.partnerId, () => props.projectId, () => props.status],
        },
);
</script>

<template>
        <div class="space-y-4">
                <div class="flex items-center justify-between">
                        <TypographyTitle class="text-lg">Comisiones</TypographyTitle>
                        <div class="flex items-center gap-2">
                                <slot name="actions" />
                                <UButton icon="i-heroicons-arrow-path" size="sm" :loading="pending" @click="refresh">Actualizar</UButton>
                        </div>
                </div>
                <div v-if="error" class="p-3 text-sm text-red-600 bg-red-50 rounded-card dark:bg-red-900/30 dark:text-red-200">
                        {{ error.message }}
                </div>
                <UTable
                        v-else
                        :rows="commissions ?? []"
                        :columns="[
                                { key: 'partner', label: 'Socio' },
                                { key: 'project', label: 'Negocio' },
                                { key: 'role', label: 'Rol' },
                                { key: 'basis', label: 'Base' },
                                { key: 'percent', label: '%' },
                                { key: 'amount', label: 'Valor' },
                                { key: 'status', label: 'Estado' },
                                { key: 'due_on', label: 'Vence' },
                                { key: 'paid_on', label: 'Pago' },
                                { key: 'notes', label: 'Notas' },
                        ]"
                >
                        <template #partner-data="{ row }">
                                <div class="space-y-1">
                                        <p class="text-sm font-medium">{{ row.partner_id?.display_name ?? 'N/A' }}</p>
                                        <p class="text-xs text-gray-500 capitalize">{{ row.partner_id?.type ?? 'sin tipo' }}</p>
                                </div>
                        </template>
                        <template #project-data="{ row }">
                                <NuxtLink v-if="row.project_id" :to="`/portal/deals/${row.project_id.id}`" class="text-primary-600">
                                        {{ row.project_id.name }}
                                </NuxtLink>
                                <span v-else class="text-gray-400">N/A</span>
                        </template>
                        <template #role-data="{ row }">
                                <UBadge variant="soft" size="xs" class="uppercase">{{ row.role }}</UBadge>
                        </template>
                        <template #basis-data="{ row }">
                                <span class="capitalize">{{ row.basis }}</span>
                        </template>
                        <template #percent-data="{ row }">
                                {{ row.percent ?? '—' }}
                        </template>
                        <template #amount-data="{ row }">
                                {{ row.amount ? formatCurrency(row.amount) : 'N/D' }}
                        </template>
                        <template #status-data="{ row }">
                                <UBadge variant="subtle" size="xs" class="uppercase">{{ row.status }}</UBadge>
                        </template>
                        <template #due_on-data="{ row }">
                                {{ row.due_on ?? '—' }}
                        </template>
                        <template #paid_on-data="{ row }">
                                {{ row.paid_on ?? '—' }}
                        </template>
                </UTable>
        </div>
</template>
